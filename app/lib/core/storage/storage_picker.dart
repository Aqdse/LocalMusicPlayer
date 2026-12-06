import 'storage_selected_resource.dart';

/// Opens platform-native pickers for selecting storage resources.
abstract interface class StoragePicker {
  /// Lets the user select a folder.
  ///
  /// Returns null when the user cancels the picker.
  Future<SelectedStorageResource?> pickFolder();

  /// Lets the user select a single file.
  ///
  /// Returns null when the user cancels the picker.
  Future<SelectedStorageResource?> pickSingleFile();
}
