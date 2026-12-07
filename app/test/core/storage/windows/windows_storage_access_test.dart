import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/storage/storage_access_result.dart';
import 'package:local_music_player/core/storage/storage_resource_ref.dart';
import 'package:local_music_player/core/storage/windows/windows_storage_access.dart';

void main() {
  group('WindowsStorageAccess', () {
    late WindowsStorageAccess access;

    test('returns available for an existing file', () async {
      access = WindowsStorageAccess(
        typeChecker: (_, {followLinks = true}) async =>
            FileSystemEntityType.file,
      );

      final result = await access.checkAccess(
        const StorageFileRef(
          locator: r'C:\Music\track.mp3',
          normalizedLocator: r'C:\Music\track.mp3',
        ),
      );

      expect(result.status, StorageAccessStatus.available);
    });

    test('returns available for an existing folder', () async {
      access = WindowsStorageAccess(
        typeChecker: (_, {followLinks = true}) async =>
            FileSystemEntityType.directory,
      );

      final result = await access.checkAccess(
        const StorageFolderRef(
          locator: r'C:\Music',
          normalizedLocator: r'C:\Music',
        ),
      );

      expect(result.status, StorageAccessStatus.available);
    });

    test('returns notFound when resource does not exist', () async {
      access = WindowsStorageAccess(
        typeChecker: (_, {followLinks = true}) async =>
            FileSystemEntityType.notFound,
      );

      final result = await access.checkAccess(
        const StorageFileRef(
          locator: r'C:\Music\missing.mp3',
          normalizedLocator: r'C:\Music\missing.mp3',
        ),
      );

      expect(result.status, StorageAccessStatus.notFound);
    });

    test('returns unavailable when resource type does not match', () async {
      access = WindowsStorageAccess(
        typeChecker: (_, {followLinks = true}) async =>
            FileSystemEntityType.directory,
      );

      final result = await access.checkAccess(
        const StorageFileRef(
          locator: r'C:\Music',
          normalizedLocator: r'C:\Music',
        ),
      );

      expect(result.status, StorageAccessStatus.unavailable);
    });

    test('maps Windows access denied error to permissionDenied', () async {
      access = WindowsStorageAccess(
        typeChecker: (_, {followLinks = true}) async {
          throw const FileSystemException(
            'Access denied',
            null,
            OSError('Access denied', 5),
          );
        },
      );

      final result = await access.checkAccess(
        const StorageFileRef(
          locator: r'C:\Restricted\track.mp3',
          normalizedLocator: r'C:\Restricted\track.mp3',
        ),
      );

      expect(result.status, StorageAccessStatus.permissionDenied);
    });

    test('maps Windows missing path error to notFound', () async {
      access = WindowsStorageAccess(
        typeChecker: (_, {followLinks = true}) async {
          throw const FileSystemException(
            'Path not found',
            null,
            OSError('Path not found', 3),
          );
        },
      );

      final result = await access.checkAccess(
        const StorageFolderRef(
          locator: r'Z:\Missing',
          normalizedLocator: r'Z:\Missing',
        ),
      );

      expect(result.status, StorageAccessStatus.notFound);
    });

    test('maps Windows sharing violation to unavailable', () async {
      access = WindowsStorageAccess(
        typeChecker: (_, {followLinks = true}) async {
          throw const FileSystemException(
            'Sharing violation',
            null,
            OSError('Sharing violation', 32),
          );
        },
      );

      final result = await access.checkAccess(
        const StorageFileRef(
          locator: r'C:\Music\locked.mp3',
          normalizedLocator: r'C:\Music\locked.mp3',
        ),
      );

      expect(result.status, StorageAccessStatus.unavailable);
    });

    test('returns unknown for an unrecognized error', () async {
      access = WindowsStorageAccess(
        typeChecker: (_, {followLinks = true}) async {
          throw Exception('Unexpected error');
        },
      );

      final result = await access.checkAccess(
        const StorageFileRef(
          locator: r'C:\Music\track.mp3',
          normalizedLocator: r'C:\Music\track.mp3',
        ),
      );

      expect(result.status, StorageAccessStatus.unknown);
    });

    test(
      'restoreAccess rechecks the resource without persisted grant',
      () async {
        var checkCount = 0;

        access = WindowsStorageAccess(
          typeChecker: (_, {followLinks = true}) async {
            checkCount++;
            return FileSystemEntityType.file;
          },
        );

        final result = await access.restoreAccess(
          resource: const StorageFileRef(
            locator: r'C:\Music\track.mp3',
            normalizedLocator: r'C:\Music\track.mp3',
          ),
          platformAccessDataJson: null,
        );

        expect(result.status, StorageAccessStatus.available);
        expect(checkCount, 1);
      },
    );

    test('confirms identical repicked file', () async {
      access = WindowsStorageAccess(
        typeChecker: (_, {followLinks = true}) async =>
            FileSystemEntityType.file,
        identityChecker: (_, _) async => true,
      );

      final previous = const StorageFileRef(
        locator: r'C:\Music\track.mp3',
        normalizedLocator: r'C:\Music\track.mp3',
      );

      final selected = const StorageFileRef(
        locator: r'C:\Music\track.mp3',
        normalizedLocator: r'C:\Music\track.mp3',
      );

      final result = await access.verifyRepickedResource(
        previousResource: previous,
        selectedResource: selected,
      );

      expect(result.identity, StorageResourceIdentity.confirmed);
      expect(result.selectedResource, same(selected));
    });

    test('returns different for another physical file', () async {
      access = WindowsStorageAccess(
        typeChecker: (_, {followLinks = true}) async =>
            FileSystemEntityType.file,
        identityChecker: (_, _) async => false,
      );

      final selected = const StorageFileRef(
        locator: r'C:\Music\other.mp3',
        normalizedLocator: r'C:\Music\other.mp3',
      );

      final result = await access.verifyRepickedResource(
        previousResource: const StorageFileRef(
          locator: r'C:\Music\track.mp3',
          normalizedLocator: r'C:\Music\track.mp3',
        ),
        selectedResource: selected,
      );

      expect(result.identity, StorageResourceIdentity.different);
    });

    test('returns unknown when previous resource is unavailable', () async {
      access = WindowsStorageAccess(
        typeChecker: (_, {followLinks = true}) async =>
            FileSystemEntityType.notFound,
      );

      final result = await access.verifyRepickedResource(
        previousResource: const StorageFileRef(
          locator: r'C:\Music\missing.mp3',
          normalizedLocator: r'C:\Music\missing.mp3',
        ),
        selectedResource: const StorageFileRef(
          locator: r'C:\Music\track.mp3',
          normalizedLocator: r'C:\Music\track.mp3',
        ),
      );

      expect(result.identity, StorageResourceIdentity.unknown);
    });

    test('returns different when resource types differ', () async {
      access = WindowsStorageAccess();

      final result = await access.verifyRepickedResource(
        previousResource: const StorageFileRef(
          locator: r'C:\Music\track.mp3',
          normalizedLocator: r'C:\Music\track.mp3',
        ),
        selectedResource: const StorageFolderRef(
          locator: r'C:\Music',
          normalizedLocator: r'C:\Music',
        ),
      );

      expect(result.identity, StorageResourceIdentity.different);
    });

    test('returns unknown when physical identity cannot be checked', () async {
      access = WindowsStorageAccess(
        typeChecker: (_, {followLinks = true}) async =>
            FileSystemEntityType.file,
        identityChecker: (_, _) async =>
            throw FileSystemException('Identity check failed'),
      );

      final result = await access.verifyRepickedResource(
        previousResource: const StorageFileRef(
          locator: r'C:\Music\track.mp3',
          normalizedLocator: r'C:\Music\track.mp3',
        ),
        selectedResource: const StorageFileRef(
          locator: r'C:\Music\track.mp3',
          normalizedLocator: r'C:\Music\track.mp3',
        ),
      );

      expect(result.identity, StorageResourceIdentity.unknown);
    });
  });
}
