import 'storage_access_result.dart';
import 'storage_resource_ref.dart';

/// Checks and restores access to previously selected storage resources.
abstract interface class StorageAccess {
  /// Checks whether the application can currently access [resource].
  Future<StorageAccessResult> checkAccess(StorageResourceRef resource);

  /// Attempts to restore access using previously persisted platform data.
  ///
  /// The platform-specific data is opaque to the common Storage contract.
  Future<StorageAccessResult> restoreAccess({
    required StorageResourceRef resource,
    required String? platformAccessDataJson,
  });

  /// Compares a previously stored resource with a resource selected again
  /// by the user.
  ///
  /// This operation must not silently replace the previously stored resource.
  Future<StorageRepickResult> verifyRepickedResource({
    required StorageResourceRef previousResource,
    required StorageResourceRef selectedResource,
  });
}
