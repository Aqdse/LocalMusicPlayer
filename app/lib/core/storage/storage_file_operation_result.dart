import 'storage_resource_ref.dart';

/// Describes the physical outcome of a file move operation.
enum StorageMoveStatus { moved, notMoved, partial, unknown }

/// Describes whether a file is known to exist at a location.
enum StorageExistenceStatus { exists, doesNotExist, unknown }

/// Result of moving a file between storage locations.
final class StorageMoveResult {
  const StorageMoveResult({
    required this.status,
    required this.sourceStatus,
    required this.destinationStatus,
    this.destination,
  });

  final StorageMoveStatus status;

  /// Known physical state of the original location after the operation.
  final StorageExistenceStatus sourceStatus;

  /// Known physical state of the destination after the operation.
  final StorageExistenceStatus destinationStatus;

  /// Destination reference when it is known.
  final StorageFileRef? destination;

  bool get isMoved => status == StorageMoveStatus.moved;
}

/// Describes the requested deletion behavior.
enum StorageDeleteMode { recycleBin, permanent }

/// Describes the physical outcome of a file deletion operation.
enum StorageDeleteStatus { deleted, notDeleted, unknown }

/// Result of deleting a file.
final class StorageDeleteResult {
  const StorageDeleteResult({required this.status, required this.mode});

  final StorageDeleteStatus status;
  final StorageDeleteMode mode;

  bool get isDeleted => status == StorageDeleteStatus.deleted;
}
