import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/storage/storage_exception.dart';
import 'package:local_music_player/core/storage/storage_resource_ref.dart';
import 'package:local_music_player/core/storage/windows/windows_storage_file_reader.dart';

void main() {
  group('WindowsStorageFileReader', () {
    late Directory temporaryDirectory;
    late WindowsStorageFileReader reader;

    setUp(() async {
      temporaryDirectory = await Directory.systemTemp.createTemp(
        'lmp_storage_file_reader_test_',
      );
      reader = WindowsStorageFileReader();
    });

    tearDown(() async {
      if (await temporaryDirectory.exists()) {
        await temporaryDirectory.delete(recursive: true);
      }
    });

    test('opens and reads a file without changing its contents', () async {
      final file = File('${temporaryDirectory.path}\\track.mp3');
      final expectedBytes = List<int>.generate(1024, (index) => index % 256);
      await file.writeAsBytes(expectedBytes);

      final handle = await reader.openRead(
        StorageFileRef(locator: file.path, normalizedLocator: file.path),
      );

      try {
        final actualBytes = await handle
            .read()
            .expand((chunk) => chunk)
            .toList();

        expect(actualBytes, expectedBytes);
      } finally {
        await handle.close();
      }
    });

    test('reads a large file in chunks no larger than 64 KB', () async {
      final file = File('${temporaryDirectory.path}\\large.mp3');
      final expectedBytes = List<int>.generate(200000, (index) => index % 256);
      await file.writeAsBytes(expectedBytes);

      final handle = await reader.openRead(
        StorageFileRef(locator: file.path, normalizedLocator: file.path),
      );

      try {
        final chunks = await handle.read().toList();

        expect(chunks.length, greaterThan(1));
        expect(chunks.every((chunk) => chunk.length <= 64 * 1024), isTrue);
        expect(chunks.expand((chunk) => chunk).toList(), expectedBytes);
      } finally {
        await handle.close();
      }
    });

    test('allows reading only once per handle', () async {
      final file = File('${temporaryDirectory.path}\\single_read.mp3');
      await file.writeAsBytes([1, 2, 3]);

      final handle = await reader.openRead(
        StorageFileRef(locator: file.path, normalizedLocator: file.path),
      );

      try {
        expect(await handle.read().expand((chunk) => chunk).toList(), [
          1,
          2,
          3,
        ]);

        await expectLater(handle.read(), emitsError(isA<StateError>()));
      } finally {
        await handle.close();
      }
    });

    test('close can be called more than once', () async {
      final file = File('${temporaryDirectory.path}\\close.mp3');
      await file.writeAsBytes([1, 2, 3]);

      final handle = await reader.openRead(
        StorageFileRef(locator: file.path, normalizedLocator: file.path),
      );

      await handle.close();
      await expectLater(handle.close(), completes);
    });

    test('reading after close produces a state error', () async {
      final file = File('${temporaryDirectory.path}\\closed.mp3');
      await file.writeAsBytes([1, 2, 3]);

      final handle = await reader.openRead(
        StorageFileRef(locator: file.path, normalizedLocator: file.path),
      );

      await handle.close();

      await expectLater(handle.read(), emitsError(isA<StateError>()));
    });

    test('wraps a missing file error in StorageException', () async {
      final file = File('${temporaryDirectory.path}\\missing.mp3');

      await expectLater(
        reader.openRead(
          StorageFileRef(locator: file.path, normalizedLocator: file.path),
        ),
        throwsA(
          isA<StorageException>().having(
            (error) => error.code,
            'code',
            StorageErrorCode.notFound,
          ),
        ),
      );
    });
  });
}
