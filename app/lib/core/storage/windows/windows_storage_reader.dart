import 'dart:io';

import 'package:path/path.dart' as p;

import '../storage_enumeration_event.dart';
import '../storage_file_entry.dart';
import '../storage_reader.dart';
import '../storage_resource_ref.dart';

/// Windows implementation of the platform-independent StorageReader.
final class WindowsStorageReader implements StorageReader {
  @override
  Stream<StorageEnumerationEvent> enumerate(
    StorageResourceRef resource,
  ) async* {
    if (resource is StorageFileRef) {
      yield* _enumerateSingleFile(resource);
      return;
    }

    yield* _enumerateFolder(resource as StorageFolderRef);
  }

  Stream<StorageEnumerationEvent> _enumerateSingleFile(
    StorageFileRef resource,
  ) async* {
    final path = resource.locator;

    try {
      final type = await FileSystemEntity.type(path);

      if (type != FileSystemEntityType.file) {
        yield StorageSubtreeError(
          resource: resource,
          message: 'The selected resource is not an accessible file.',
        );
        yield const StorageEnumerationFinished(
          StorageEnumerationCoverage.failed,
        );
        return;
      }
    } catch (error) {
      yield StorageSubtreeError(resource: resource, message: error.toString());
      yield const StorageEnumerationFinished(StorageEnumerationCoverage.failed);
      return;
    }

    yield* _discoverFile(File(path));

    yield const StorageEnumerationFinished(StorageEnumerationCoverage.complete);
  }

  Stream<StorageEnumerationEvent> _enumerateFolder(
    StorageFolderRef resource,
  ) async* {
    final rootPath = p.normalize(p.absolute(resource.locator));

    try {
      final type = await FileSystemEntity.type(rootPath);

      if (type != FileSystemEntityType.directory) {
        yield StorageSubtreeError(
          resource: resource,
          message: 'The selected folder is not accessible.',
        );
        yield const StorageEnumerationFinished(
          StorageEnumerationCoverage.failed,
        );
        return;
      }
    } catch (error) {
      yield StorageSubtreeError(resource: resource, message: error.toString());
      yield const StorageEnumerationFinished(StorageEnumerationCoverage.failed);
      return;
    }

    final pendingDirectories = <Directory>[Directory(rootPath)];

    var partial = false;
    var anyListingSucceeded = false;
    var rootListingSucceeded = false;

    while (pendingDirectories.isNotEmpty) {
      final current = pendingDirectories.removeLast();
      var currentListingSucceeded = false;

      try {
        await for (final entity in current.list(followLinks: false)) {
          try {
            if (entity is File) {
              yield* _discoverFile(entity, rootPath: rootPath);
              continue;
            }

            if (entity is Directory) {
              final noFollowType = await FileSystemEntity.type(
                entity.path,
                followLinks: false,
              );

              if (noFollowType == FileSystemEntityType.link) {
                final targetType = await FileSystemEntity.type(entity.path);

                if (targetType == FileSystemEntityType.file) {
                  yield* _discoverFile(File(entity.path), rootPath: rootPath);
                } else {
                  partial = true;
                  yield StorageSubtreeError(
                    resource: _folderRef(entity.path),
                    message: 'A directory reparse point was skipped.',
                  );
                }

                continue;
              }

              if (noFollowType == FileSystemEntityType.directory) {
                pendingDirectories.add(entity);
                continue;
              }

              partial = true;
              yield StorageSubtreeError(
                resource: _folderRef(entity.path),
                message: 'Unable to determine the directory type.',
              );
              continue;
            }

            if (entity is Link) {
              final targetType = await FileSystemEntity.type(entity.path);

              if (targetType == FileSystemEntityType.file) {
                yield* _discoverFile(File(entity.path), rootPath: rootPath);
              } else {
                partial = true;
                yield StorageSubtreeError(
                  resource: _folderRef(entity.path),
                  message: 'A directory link or unresolved link was skipped.',
                );
              }
            }
          } catch (error) {
            partial = true;

            yield StorageSubtreeError(
              resource: entity is File
                  ? _fileRef(entity.path)
                  : _folderRef(entity.path),
              message: error.toString(),
            );
          }
        }

        currentListingSucceeded = true;
        anyListingSucceeded = true;
      } catch (error) {
        partial = true;

        yield StorageSubtreeError(
          resource: _folderRef(current.path),
          message: error.toString(),
        );
      }

      if (p.equals(p.normalize(p.absolute(current.path)), rootPath)) {
        rootListingSucceeded = currentListingSucceeded;
      }
    }

    final coverage = !anyListingSucceeded
        ? StorageEnumerationCoverage.failed
        : partial || !rootListingSucceeded
        ? StorageEnumerationCoverage.partial
        : StorageEnumerationCoverage.complete;

    yield StorageEnumerationFinished(coverage);
  }

  Stream<StorageEnumerationEvent> _discoverFile(
    File file, {
    String? rootPath,
  }) async* {
    final resource = _fileRef(file.path);

    int? sizeBytes;
    int? modifiedAt;
    String? metadataError;

    try {
      final stat = await file.stat();

      if (stat.type == FileSystemEntityType.file) {
        sizeBytes = stat.size >= 0 ? stat.size : null;
        modifiedAt = stat.modified.toUtc().millisecondsSinceEpoch;
      } else {
        metadataError = 'The file is no longer accessible as a regular file.';
      }
    } catch (error) {
      metadataError = error.toString();
    }

    yield StorageFileDiscovered(
      StorageFileEntry(
        resource: resource,
        displayName: p.basename(file.path),
        relativePath: rootPath == null
            ? null
            : _relativePath(file.path, rootPath),
        sizeBytes: sizeBytes,
        modifiedAt: modifiedAt,
        mimeType: null,
      ),
    );

    if (metadataError != null) {
      yield StorageFileMetadataError(file: resource, message: metadataError);
    }
  }

  StorageFileRef _fileRef(String path) {
    return StorageFileRef(
      locator: path,
      normalizedLocator: p.normalize(p.absolute(path)),
    );
  }

  StorageFolderRef _folderRef(String path) {
    return StorageFolderRef(
      locator: path,
      normalizedLocator: p.normalize(p.absolute(path)),
    );
  }

  String? _relativePath(String filePath, String rootPath) {
    final relative = p.relative(filePath, from: rootPath).replaceAll('\\', '/');

    if (relative == '.' ||
        relative == '..' ||
        relative.startsWith('../') ||
        p.isAbsolute(relative)) {
      return null;
    }

    return relative;
  }
}
