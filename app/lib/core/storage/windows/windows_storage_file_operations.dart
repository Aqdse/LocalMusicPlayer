
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../storage_exception.dart';
import '../storage_file_operations.dart';
import '../storage_file_operation_result.dart';
import '../storage_resource_ref.dart';

/// Windows implementation of platform-independent StorageFileOperations.
///
/// File operations are executed by the native Windows MethodChannel.
final class WindowsStorageFileOperations implements StorageFileOperations {
  WindowsStorageFileOperations({MethodChannel? channel})
    : _channel =
          channel ??
          const MethodChannel('local_music_player/storage_file_operations');

  final MethodChannel _channel;

  @override
  Future<StorageMoveResult> moveFile({
    required StorageFileRef source,
    required StorageFolderRef destination,
  }) async {
    final sourcePath = p.normalize(p.absolute(source.locator));
    final destinationPath = p.normalize(
      p.absolute(p.join(destination.locator, p.basename(source.locator))),
    );

    final Map<String, Object?> response;

    try {
      final result = await _channel.invokeMapMethod<String, Object?>(
        'moveFile',
        <String, Object?>{'source': sourcePath, 'destination': destinationPath},
      );

      if (result == null) {
        throw const StorageException(
          code: StorageErrorCode.unknown,
          message: 'Windows returned an empty move result.',
        );
      }

      response = result;
    } on PlatformException catch (error) {
      throw _toStorageException(error);
    } on MissingPluginException catch (error) {
      throw StorageException(
        code: StorageErrorCode.unsupportedOperation,
        message: 'Windows file operations channel is unavailable.',
        cause: error,
      );
    }

    final status = _moveStatus(response['status']);
    final sourceStatus = _existenceStatus(response['sourceStatus']);
    final destinationStatus = _existenceStatus(response['destinationStatus']);
    final destinationValue = response['destination'];

    if (destinationValue != null && destinationValue is! String) {
      throw const StorageException(
        code: StorageErrorCode.unknown,
        message: 'Windows returned an invalid destination path.',
      );
    }

    final returnedDestination = destinationValue as String?;

    if (status == StorageMoveStatus.moved &&
        (sourceStatus != StorageExistenceStatus.doesNotExist ||
            destinationStatus != StorageExistenceStatus.exists ||
            returnedDestination == null ||
            returnedDestination.isEmpty ||
            returnedDestination != destinationPath)) {
      throw const StorageException(
        code: StorageErrorCode.unknown,
        message: 'Windows returned an inconsistent move result.',
      );
    }

    if (status == StorageMoveStatus.notMoved &&
        (sourceStatus != StorageExistenceStatus.exists ||
            destinationStatus != StorageExistenceStatus.exists)) {
      throw const StorageException(
        code: StorageErrorCode.unknown,
        message: 'Windows returned an inconsistent not-moved result.',
      );
    }

    return StorageMoveResult(
      status: status,
      sourceStatus: sourceStatus,
      destinationStatus: destinationStatus,
      destination: returnedDestination == null
          ? null
          : StorageFileRef(
              locator: returnedDestination,
              normalizedLocator: p.normalize(p.absolute(returnedDestination)),
            ),
    );
  }

  @override
  Future<StorageDeleteResult> deleteFile({
    required StorageFileRef file,
    StorageDeleteMode mode = StorageDeleteMode.recycleBin,
  }) async {
    final Map<String, Object?> response;

    try {
      final result = await _channel.invokeMapMethod<String, Object?>(
        'deleteFile',
        <String, Object?>{
          'file': p.normalize(p.absolute(file.locator)),
          'mode': _deleteModeName(mode),
        },
      );

      if (result == null) {
        throw const StorageException(
          code: StorageErrorCode.unknown,
          message: 'Windows returned an empty delete result.',
        );
      }

      response = result;
    } on PlatformException catch (error) {
      throw _toStorageException(error);
    } on MissingPluginException catch (error) {
      throw StorageException(
        code: StorageErrorCode.unsupportedOperation,
        message: 'Windows file operations channel is unavailable.',
        cause: error,
      );
    }

    final status = _deleteStatus(response['status']);
    final returnedMode = _deleteMode(response['mode']);

    if (returnedMode != mode) {
      throw const StorageException(
        code: StorageErrorCode.unknown,
        message: 'Windows returned a different delete mode.',
      );
    }

    return StorageDeleteResult(status: status, mode: returnedMode);
  }

  StorageMoveStatus _moveStatus(Object? value) {
    return switch (value) {
      'moved' => StorageMoveStatus.moved,
      'notMoved' => StorageMoveStatus.notMoved,
      'partial' => StorageMoveStatus.partial,
      'unknown' => StorageMoveStatus.unknown,
      _ => throw const StorageException(
        code: StorageErrorCode.unknown,
        message: 'Windows returned an invalid move status.',
      ),
    };
  }

  StorageExistenceStatus _existenceStatus(Object? value) {
    return switch (value) {
      'exists' => StorageExistenceStatus.exists,
      'doesNotExist' => StorageExistenceStatus.doesNotExist,
      'unknown' => StorageExistenceStatus.unknown,
      _ => throw const StorageException(
        code: StorageErrorCode.unknown,
        message: 'Windows returned an invalid file existence status.',
      ),
    };
  }

  StorageDeleteStatus _deleteStatus(Object? value) {
    return switch (value) {
      'deleted' => StorageDeleteStatus.deleted,
      'notDeleted' => StorageDeleteStatus.notDeleted,
      'unknown' => StorageDeleteStatus.unknown,
      _ => throw const StorageException(
        code: StorageErrorCode.unknown,
        message: 'Windows returned an invalid delete status.',
      ),
    };
  }

  String _deleteModeName(StorageDeleteMode mode) {
    return switch (mode) {
      StorageDeleteMode.recycleBin => 'recycleBin',
      StorageDeleteMode.permanent => 'permanent',
    };
  }

  StorageDeleteMode _deleteMode(Object? value) {
    return switch (value) {
      'recycleBin' => StorageDeleteMode.recycleBin,
      'permanent' => StorageDeleteMode.permanent,
      _ => throw const StorageException(
        code: StorageErrorCode.unknown,
        message: 'Windows returned an invalid delete mode.',
      ),
    };
  }

  StorageException _toStorageException(PlatformException error) {
    final code = switch (error.code) {
      'permissionDenied' => StorageErrorCode.permissionDenied,
      'notFound' => StorageErrorCode.notFound,
      'alreadyExists' => StorageErrorCode.alreadyExists,
      'unsupportedOperation' => StorageErrorCode.unsupportedOperation,
      'invalidResource' => StorageErrorCode.invalidResource,
      'ioError' => StorageErrorCode.ioError,
      _ => StorageErrorCode.unknown,
    };

    return StorageException(
      code: code,
      message: error.message ?? 'Windows file operation failed.',
      cause: error,
    );
  }
}
