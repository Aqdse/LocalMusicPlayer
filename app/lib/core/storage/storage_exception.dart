/// Categories of errors that can occur in the Storage layer.
enum StorageErrorCode {
  permissionDenied,
  notFound,
  alreadyExists,
  unsupportedOperation,
  invalidResource,
  accessUnavailable,
  ioError,
  unknown,
}

/// An error raised by a Storage implementation.
final class StorageException implements Exception {
  const StorageException({
    required this.code,
    required this.message,
    this.cause,
  });

  final StorageErrorCode code;
  final String message;

  /// Original platform or system error, if available.
  final Object? cause;

  @override
  String toString() {
    return 'StorageException(${code.name}): $message';
  }
}
