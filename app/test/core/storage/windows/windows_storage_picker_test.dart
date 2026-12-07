import 'package:file_selector/file_selector.dart' as file_selector;
import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/storage/storage_exception.dart';
import 'package:local_music_player/core/storage/storage_resource_ref.dart';
import 'package:local_music_player/core/storage/windows/windows_storage_picker.dart';
import 'package:path/path.dart' as p;

void main() {
  group('WindowsStoragePicker', () {
    test('returns selected folder with normalized locator', () async {
      const selectedPath = 'C:\\Music\\Collection';
      final picker = WindowsStoragePicker(
        pickFolder: () async => selectedPath,
      );

      final result = await picker.pickFolder();

      expect(result, isNotNull);
      expect(result!.resource, isA<StorageFolderRef>());
      expect(result.resource.locator, selectedPath);
      expect(
        result.resource.normalizedLocator,
        p.normalize(p.absolute(selectedPath)),
      );
      expect(result.displayName, 'Collection');
      expect(result.platformAccessDataJson, isNull);
    });

    test('returns selected file with normalized locator', () async {
      const selectedPath = 'C:\\Music\\track.mp3';
      final picker = WindowsStoragePicker(
        pickSingleFile: () async => file_selector.XFile(selectedPath),
      );

      final result = await picker.pickSingleFile();

      expect(result, isNotNull);
      expect(result!.resource, isA<StorageFileRef>());
      expect(result.resource.locator, selectedPath);
      expect(
        result.resource.normalizedLocator,
        p.normalize(p.absolute(selectedPath)),
      );
      expect(result.displayName, 'track.mp3');
      expect(result.platformAccessDataJson, isNull);
    });

    test('returns null when folder selection is cancelled', () async {
      final picker = WindowsStoragePicker(
        pickFolder: () async => null,
      );

      expect(await picker.pickFolder(), isNull);
    });

    test('returns null when file selection is cancelled', () async {
      final picker = WindowsStoragePicker(
        pickSingleFile: () async => null,
      );

      expect(await picker.pickSingleFile(), isNull);
    });

    test('wraps folder picker errors in StorageException', () async {
      final originalError = Exception('Folder picker failed');
      final picker = WindowsStoragePicker(
        pickFolder: () async => throw originalError,
      );

      await expectLater(
        picker.pickFolder(),
        throwsA(
          isA<StorageException>()
              .having(
                (error) => error.code,
                'code',
                StorageErrorCode.ioError,
              )
              .having(
                (error) => error.cause,
                'cause',
                same(originalError),
              ),
        ),
      );
    });

    test('wraps file picker errors in StorageException', () async {
      final originalError = Exception('File picker failed');
      final picker = WindowsStoragePicker(
        pickSingleFile: () async => throw originalError,
      );

      await expectLater(
        picker.pickSingleFile(),
        throwsA(
          isA<StorageException>()
              .having(
                (error) => error.code,
                'code',
                StorageErrorCode.ioError,
              )
              .having(
                (error) => error.cause,
                'cause',
                same(originalError),
              ),
        ),
      );
    });
  });
}