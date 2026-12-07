import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:local_music_player/core/storage/storage_enumeration_event.dart';
import 'package:local_music_player/core/storage/storage_resource_ref.dart';
import 'package:local_music_player/core/storage/windows/windows_storage_reader.dart';

void main() {
  late Directory temporaryDirectory;
  late WindowsStorageReader reader;

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'lmp_storage_reader_test_',
    );
    reader = WindowsStorageReader();
  });

  tearDown(() async {
    if (await temporaryDirectory.exists()) {
      await temporaryDirectory.delete(recursive: true);
    }
  });

  StorageFolderRef folderRef(String path) {
    return StorageFolderRef(
      locator: path,
      normalizedLocator: p.normalize(p.absolute(path)),
    );
  }

  StorageFileRef fileRef(String path) {
    return StorageFileRef(
      locator: path,
      normalizedLocator: p.normalize(p.absolute(path)),
    );
  }

  group('WindowsStorageReader', () {
    test('recursively discovers files without filtering extensions', () async {
      final nestedDirectory = Directory(
        p.join(temporaryDirectory.path, 'nested'),
      );
      await nestedDirectory.create();

      final firstFile = File(p.join(temporaryDirectory.path, 'track.mp3'));
      final secondFile = File(p.join(nestedDirectory.path, 'document.txt'));

      await firstFile.writeAsString('audio');
      await secondFile.writeAsString('text');

      final events = await reader
          .enumerate(folderRef(temporaryDirectory.path))
          .toList();

      final discovered = events.whereType<StorageFileDiscovered>().toList();

      expect(discovered, hasLength(2));

      final relativePaths = discovered
          .map((event) => event.entry.relativePath)
          .toSet();

      expect(relativePaths, contains('track.mp3'));
      expect(relativePaths, contains('nested/document.txt'));

      final finished = events.whereType<StorageEnumerationFinished>().single;
      expect(finished.coverage, StorageEnumerationCoverage.complete);
    });

    test('discovers a single file with no relative path', () async {
      final file = File(p.join(temporaryDirectory.path, 'single.mp3'));
      await file.writeAsString('audio');

      final events = await reader.enumerate(fileRef(file.path)).toList();

      final discovered = events.whereType<StorageFileDiscovered>().single;

      expect(discovered.entry.displayName, 'single.mp3');
      expect(discovered.entry.relativePath, isNull);
      expect(discovered.entry.sizeBytes, 5);
      expect(discovered.entry.modifiedAt, isNotNull);

      final finished = events.whereType<StorageEnumerationFinished>().single;
      expect(finished.coverage, StorageEnumerationCoverage.complete);
    });

    test('reports an empty folder as completely enumerated', () async {
      final events = await reader
          .enumerate(folderRef(temporaryDirectory.path))
          .toList();

      expect(events.whereType<StorageFileDiscovered>(), isEmpty);
      expect(events.whereType<StorageSubtreeError>(), isEmpty);

      final finished = events.whereType<StorageEnumerationFinished>().single;
      expect(finished.coverage, StorageEnumerationCoverage.complete);
    });

    test('reports a missing folder as failed without stream error', () async {
      final missingPath = p.join(temporaryDirectory.path, 'missing');

      final events = await reader.enumerate(folderRef(missingPath)).toList();

      expect(events.whereType<StorageSubtreeError>(), hasLength(1));

      final finished = events.whereType<StorageEnumerationFinished>().single;
      expect(finished.coverage, StorageEnumerationCoverage.failed);
    });

    test(
      'reports a missing single file as failed without stream error',
      () async {
        final missingPath = p.join(temporaryDirectory.path, 'missing.mp3');

        final events = await reader.enumerate(fileRef(missingPath)).toList();

        expect(events.whereType<StorageSubtreeError>(), hasLength(1));

        final finished = events.whereType<StorageEnumerationFinished>().single;
        expect(finished.coverage, StorageEnumerationCoverage.failed);
      },
    );

    test(
      'stops enumeration when the consumer cancels the subscription',
      () async {
        final firstFile = File(p.join(temporaryDirectory.path, 'first.mp3'));
        final secondFile = File(p.join(temporaryDirectory.path, 'second.mp3'));

        await firstFile.writeAsString('first');
        await secondFile.writeAsString('second');

        final events = <StorageEnumerationEvent>[];
        final cancelled = Completer<void>();

        late StreamSubscription<StorageEnumerationEvent> subscription;

        subscription = reader
            .enumerate(folderRef(temporaryDirectory.path))
            .listen((event) {
              events.add(event);

              if (event is StorageFileDiscovered) {
                subscription.cancel().then((_) {
                  cancelled.complete();
                });
              }
            });

        await cancelled.future;

        expect(events.whereType<StorageFileDiscovered>(), hasLength(1));
        expect(events.whereType<StorageEnumerationFinished>(), isEmpty);
      },
    );

    test('does not traverse a Windows directory junction', () async {
      final sourceDirectory = Directory(
        p.join(temporaryDirectory.path, 'source'),
      );
      final targetDirectory = Directory(
        p.join(temporaryDirectory.path, 'target'),
      );

      await sourceDirectory.create();
      await targetDirectory.create();

      final targetFile = File(
        p.join(targetDirectory.path, 'must_not_be_discovered.mp3'),
      );
      await targetFile.writeAsString('outside');

      final junctionPath = p.join(sourceDirectory.path, 'junction');

      final result = await Process.run('powershell.exe', [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        'New-Item -ItemType Junction '
            '-Path "$junctionPath" '
            '-Target "${targetDirectory.path}" | Out-Null',
      ]);

      expect(
        result.exitCode,
        0,
        reason: 'Could not create junction: ${result.stdout} ${result.stderr}',
      );

      final junctionType = await FileSystemEntity.type(
        junctionPath,
        followLinks: false,
      );
      expect(junctionType, FileSystemEntityType.link);

      final events = await reader
          .enumerate(folderRef(sourceDirectory.path))
          .toList();

      expect(events.whereType<StorageFileDiscovered>(), isEmpty);

      final subtreeErrors = events.whereType<StorageSubtreeError>().toList();
      expect(subtreeErrors, hasLength(1));
      expect(
        subtreeErrors.single.message,
        'A directory link or unresolved link was skipped.',
      );

      final finished = events.whereType<StorageEnumerationFinished>().single;
      expect(finished.coverage, StorageEnumerationCoverage.partial);

      await Directory(junctionPath).delete();
    });
  });
}
