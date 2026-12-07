import 'package:file_selector/file_selector.dart' as file_selector;
import 'package:path/path.dart' as p;

import '../storage_exception.dart';
import '../storage_picker.dart';
import '../storage_resource_ref.dart';
import '../storage_selected_resource.dart';

/// Windows implementation of the platform-independent StoragePicker.
final class WindowsStoragePicker implements StoragePicker {
  WindowsStoragePicker({
    Future<String?> Function()? pickFolder,
    Future<file_selector.XFile?> Function()? pickSingleFile,
  }) : _pickFolder = pickFolder ?? file_selector.getDirectoryPath,
       _pickSingleFile = pickSingleFile ?? file_selector.openFile;

  final Future<String?> Function() _pickFolder;
  final Future<file_selector.XFile?> Function() _pickSingleFile;

  @override
  Future<SelectedStorageResource?> pickFolder() async {
    final String? path;

    try {
      path = await _pickFolder();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        StorageException(
          code: StorageErrorCode.ioError,
          message: 'Windows folder picker failed.',
          cause: error,
        ),
        stackTrace,
      );
    }

    if (path == null) {
      return null;
    }

    return _createSelectedResource(path, isFolder: true);
  }

  @override
  Future<SelectedStorageResource?> pickSingleFile() async {
    final file_selector.XFile? file;

    try {
      file = await _pickSingleFile();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        StorageException(
          code: StorageErrorCode.ioError,
          message: 'Windows file picker failed.',
          cause: error,
        ),
        stackTrace,
      );
    }

    if (file == null) {
      return null;
    }

    return _createSelectedResource(file.path, isFolder: false);
  }

  SelectedStorageResource _createSelectedResource(
    String path, {
    required bool isFolder,
  }) {
    if (path.isEmpty) {
      throw const StorageException(
        code: StorageErrorCode.invalidResource,
        message: 'Windows picker returned an empty path.',
      );
    }

    final normalizedPath = p.normalize(p.absolute(path));
    final displayName = p.basename(normalizedPath);

    return SelectedStorageResource(
      resource: isFolder
          ? StorageFolderRef(locator: path, normalizedLocator: normalizedPath)
          : StorageFileRef(locator: path, normalizedLocator: normalizedPath),
      displayName: displayName.isEmpty ? normalizedPath : displayName,
    );
  }
}
