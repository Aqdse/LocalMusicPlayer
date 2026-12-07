import 'dart:io';

import '../storage_exception.dart';
import '../storage_file_reader.dart';
import '../storage_resource_ref.dart';

/// Windows implementation of platform-independent StorageFileReader.
final class WindowsStorageFileReader implements StorageFileReader {
  static const int _chunkSize = 64 * 1024;

  @override
  Future<StorageFileHandle> openRead(StorageFileRef file) async {
    try {
      final handle = await File(file.locator).open(mode: FileMode.read);
      return _WindowsStorageFileHandle(handle);
    } catch (error) {
      throw StorageException(
        code: _errorCode(error),
        message: 'Unable to open the selected file for reading.',
        cause: error,
      );
    }
  }

  StorageErrorCode _errorCode(Object error) {
    if (error is FileSystemException) {
      final code = error.osError?.errorCode;

      if (code == 5) {
        return StorageErrorCode.permissionDenied;
      }

      if (code == 2 || code == 3) {
        return StorageErrorCode.notFound;
      }

      if (code == 32 || code == 33) {
        return StorageErrorCode.accessUnavailable;
      }

      return StorageErrorCode.ioError;
    }

    return StorageErrorCode.unknown;
  }
}

final class _WindowsStorageFileHandle implements StorageFileHandle {
  _WindowsStorageFileHandle(this._file);

  final RandomAccessFile _file;

  bool _readStarted = false;
  Future<void>? _closeFuture;

  @override
  Stream<List<int>> read() async* {
    if (_closeFuture != null) {
      throw StateError('The file handle is already closed.');
    }

    if (_readStarted) {
      throw StateError('The file handle can only be read once.');
    }

    _readStarted = true;

    while (_closeFuture == null) {
      final chunk = await _file.read(WindowsStorageFileReader._chunkSize);

      if (chunk.isEmpty) {
        break;
      }

      yield chunk;
    }
  }

  @override
  Future<void> close() {
    return _closeFuture ??= _file.close();
  }
}
