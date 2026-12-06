import 'storage_resource_ref.dart';

/// A resource selected by the user through a platform storage picker.
final class SelectedStorageResource {
  const SelectedStorageResource({
    required this.resource,
    required this.displayName,
    this.platformAccessDataJson,
  });

  /// The selected folder or file.
  final StorageResourceRef resource;

  /// Human-readable name provided by the platform.
  final String displayName;

  /// Optional platform-specific access data that can be persisted by
  /// the application and supplied later when restoring access.
  ///
  /// The Storage layer treats this value as opaque data.
  final String? platformAccessDataJson;
}
