import 'storage_file_operation_result.dart';
import 'storage_resource_ref.dart';

/// Performs physical file operations on storage resources.
abstract interface class StorageFileOperations {
  /// Moves [source] into [destination].
  ///
  /// The operation must never overwrite an existing destination file.
  /// If a file with the same name already exists in [destination],
  /// the operation must not move [source] and must report [StorageMoveStatus.notMoved].
  ///
  /// The implementation must not automatically rename either file.
  ///
  /// Preconditions that prevent the operation from starting should be
  /// reported as StorageException by the implementation.
  ///
  /// The result describes the known physical state after the operation.
  Future<StorageMoveResult> moveFile({
    required StorageFileRef source,
    required StorageFolderRef destination,
  });

  /// Deletes [file] using the requested deletion mode.
  ///
  /// If recycle-bin deletion is unsupported, the implementation must not
  /// silently fall back to permanent deletion.
  ///
  /// Deleting a file that is already absent is considered successful.
  Future<StorageDeleteResult> deleteFile({
    required StorageFileRef file,
    StorageDeleteMode mode = StorageDeleteMode.recycleBin,
  });
}
