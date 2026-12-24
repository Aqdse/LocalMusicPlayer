import '../storage_access.dart';
import '../storage_change_event.dart';
import '../storage_file_operations.dart';
import '../storage_file_reader.dart';
import '../storage_picker.dart';
import '../storage_reader.dart';
import '../storage_service.dart';
import 'windows_storage_access.dart';
import 'windows_storage_change_monitor.dart';
import 'windows_storage_file_operations.dart';
import 'windows_storage_file_reader.dart';
import 'windows_storage_picker.dart';
import 'windows_storage_reader.dart';

final class WindowsStorageService implements StorageService, StorageChangeMonitorProvider {
  WindowsStorageService()
    : picker = WindowsStoragePicker(),
      access = WindowsStorageAccess(),
      reader = WindowsStorageReader(),
      fileReader = WindowsStorageFileReader(),
      fileOperations = WindowsStorageFileOperations(),
      changeMonitor = const WindowsStorageChangeMonitor();

  @override
  final StorageChangeMonitor changeMonitor;

  @override
  final StoragePicker picker;

  @override
  final StorageAccess access;

  @override
  final StorageReader reader;

  @override
  final StorageFileReader fileReader;

  @override
  final StorageFileOperations fileOperations;
}
