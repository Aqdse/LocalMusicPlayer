import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/storage/storage_access.dart';
import 'package:local_music_player/core/storage/storage_file_operations.dart';
import 'package:local_music_player/core/storage/storage_change_event.dart';
import 'package:local_music_player/core/storage/windows/windows_storage_change_monitor.dart';
import 'package:local_music_player/core/storage/storage_file_reader.dart';
import 'package:local_music_player/core/storage/storage_picker.dart';
import 'package:local_music_player/core/storage/storage_reader.dart';
import 'package:local_music_player/core/storage/storage_service.dart';
import 'package:local_music_player/core/storage/windows/windows_storage_access.dart';
import 'package:local_music_player/core/storage/windows/windows_storage_file_operations.dart';
import 'package:local_music_player/core/storage/windows/windows_storage_file_reader.dart';
import 'package:local_music_player/core/storage/windows/windows_storage_picker.dart';
import 'package:local_music_player/core/storage/windows/windows_storage_reader.dart';
import 'package:local_music_player/core/storage/windows/windows_storage_service.dart';

void main() {
  group('WindowsStorageService', () {
    test('implements StorageService', () {
      final StorageService service = WindowsStorageService();

      expect(service, isA<StorageService>());
    });

    test('provides Windows Storage components and optional change monitoring', () {
      final service = WindowsStorageService();

      expect(service.picker, isA<WindowsStoragePicker>());
      expect(service.access, isA<WindowsStorageAccess>());
      expect(service.reader, isA<WindowsStorageReader>());
      expect(service.fileReader, isA<WindowsStorageFileReader>());
      expect(service.fileOperations, isA<WindowsStorageFileOperations>());
      expect(service, isA<StorageChangeMonitorProvider>());
      expect(service.changeMonitor, isA<WindowsStorageChangeMonitor>());
    });

    test('exposes components through platform-independent contracts', () {
      final service = WindowsStorageService();

      expect(service.picker, isA<StoragePicker>());
      expect(service.access, isA<StorageAccess>());
      expect(service.reader, isA<StorageReader>());
      expect(service.fileReader, isA<StorageFileReader>());
      expect(service.fileOperations, isA<StorageFileOperations>());
    });
  });
}
