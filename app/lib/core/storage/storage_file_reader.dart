
import 'storage_resource_ref.dart';

/// An opened file that can be read incrementally.
abstract interface class StorageFileHandle {
  /// Reads the file content as a stream of bytes.
  ///
  /// The implementation must not load the entire file into memory.
  /// Reading is a single-use operation for each handle.
  Stream<List<int>> read();

  /// Releases the underlying platform resources.
  ///
  /// Must be safe to call multiple times.
  /// The caller must close the handle after reading completes,
  /// fails, or is cancelled.
  Future<void> close();
}

/// Opens storage files for streaming access.
abstract interface class StorageFileReader {
  /// Opens [file] for reading.
  ///
  /// The returned handle must be closed when reading is finished
  /// or cancelled.
  Future<StorageFileHandle> openRead(StorageFileRef file);
}
