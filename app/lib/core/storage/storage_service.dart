import 'storage_access.dart';
import 'storage_file_operations.dart';
import 'storage_file_reader.dart';
import 'storage_picker.dart';
import 'storage_reader.dart';

/// Main platform-independent entry point to storage capabilities.
///
/// A platform implementation provides the individual capabilities through
/// this interface. The Storage layer does not depend on the database,
/// Media Library, or Playback Core.
abstract interface class StorageService {
  StoragePicker get picker;

  StorageAccess get access;

  StorageReader get reader;

  StorageFileReader get fileReader;

  StorageFileOperations get fileOperations;
}
