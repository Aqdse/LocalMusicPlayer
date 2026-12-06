import 'storage_resource_ref.dart';

/// Current access state of a storage resource.
enum StorageAccessStatus {
  available,
  unavailable,
  permissionDenied,
  notFound,
  unknown,
}

/// Result of checking whether a previously selected resource is accessible.
final class StorageAccessResult {
  const StorageAccessResult({required this.status});

  final StorageAccessStatus status;

  bool get isAvailable => status == StorageAccessStatus.available;
}

/// Result of comparing a newly selected resource with a previously stored one.
enum StorageResourceIdentity { confirmed, different, unknown }

/// Result of verifying a resource selected again by the user.
final class StorageRepickResult {
  const StorageRepickResult({
    required this.identity,
    required this.selectedResource,
  });

  final StorageResourceIdentity identity;

  /// The resource selected during the current picker operation.
  final StorageResourceRef selectedResource;
}
