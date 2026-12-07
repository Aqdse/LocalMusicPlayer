import 'dart:io';

import 'package:path/path.dart' as p;

import '../storage_access.dart';
import '../storage_access_result.dart';
import '../storage_resource_ref.dart';

typedef WindowsEntityTypeChecker = Future<FileSystemEntityType> Function(
  String path, {
  bool followLinks,
});

typedef WindowsEntityIdentityChecker = Future<bool> Function(
  String firstPath,
  String secondPath,
);

/// Windows implementation of platform-independent StorageAccess.
final class WindowsStorageAccess implements StorageAccess {
  WindowsStorageAccess({
    WindowsEntityTypeChecker? typeChecker,
    WindowsEntityIdentityChecker? identityChecker,
  }) : _typeChecker = typeChecker ?? FileSystemEntity.type,
       _identityChecker = identityChecker ?? FileSystemEntity.identical;

  final WindowsEntityTypeChecker _typeChecker;
  final WindowsEntityIdentityChecker _identityChecker;

  @override
  Future<StorageAccessResult> checkAccess(StorageResourceRef resource) async {
    try {
      final type = await _typeChecker(resource.locator);

      if (type == FileSystemEntityType.notFound) {
        return const StorageAccessResult(status: StorageAccessStatus.notFound);
      }

      final expectedType = resource is StorageFileRef
          ? FileSystemEntityType.file
          : FileSystemEntityType.directory;

      if (type == expectedType) {
        return const StorageAccessResult(status: StorageAccessStatus.available);
      }

      return const StorageAccessResult(status: StorageAccessStatus.unavailable);
    } catch (error) {
      return StorageAccessResult(status: _statusFromError(error));
    }
  }

  @override
  Future<StorageAccessResult> restoreAccess({
    required StorageResourceRef resource,
    required String? platformAccessDataJson,
  }) {
    // Windows filesystem paths do not use persisted access grants.
    // Recheck the resource instead of pretending to restore a grant.
    return checkAccess(resource);
  }

  @override
  Future<StorageRepickResult> verifyRepickedResource({
    required StorageResourceRef previousResource,
    required StorageResourceRef selectedResource,
  }) async {
    if (previousResource.runtimeType != selectedResource.runtimeType) {
      return StorageRepickResult(
        identity: StorageResourceIdentity.different,
        selectedResource: selectedResource,
      );
    }

    final previousPath = _normalize(previousResource.locator);
    final selectedPath = _normalize(selectedResource.locator);

    final previousAccess = await checkAccess(previousResource);
    if (!previousAccess.isAvailable) {
      return StorageRepickResult(
        identity: StorageResourceIdentity.unknown,
        selectedResource: selectedResource,
      );
    }

    final selectedAccess = await checkAccess(selectedResource);
    if (!selectedAccess.isAvailable) {
      return StorageRepickResult(
        identity: StorageResourceIdentity.unknown,
        selectedResource: selectedResource,
      );
    }

    try {
      final identical = await _identityChecker(previousPath, selectedPath);

      return StorageRepickResult(
        identity: identical
            ? StorageResourceIdentity.confirmed
            : StorageResourceIdentity.different,
        selectedResource: selectedResource,
      );
    } catch (_) {
      return StorageRepickResult(
        identity: StorageResourceIdentity.unknown,
        selectedResource: selectedResource,
      );
    }
  }

  String _normalize(String path) {
    return p.normalize(p.absolute(path));
  }

  StorageAccessStatus _statusFromError(Object error) {
    if (error is FileSystemException) {
      final errorCode = error.osError?.errorCode;

      if (errorCode == 5) {
        // ERROR_ACCESS_DENIED
        return StorageAccessStatus.permissionDenied;
      }

      if (errorCode == 2 || errorCode == 3) {
        // ERROR_FILE_NOT_FOUND / ERROR_PATH_NOT_FOUND
        return StorageAccessStatus.notFound;
      }

      if (errorCode == 32 || errorCode == 33) {
        // ERROR_SHARING_VIOLATION / ERROR_LOCK_VIOLATION
        return StorageAccessStatus.unavailable;
      }
    }

    return StorageAccessStatus.unknown;
  }
}
