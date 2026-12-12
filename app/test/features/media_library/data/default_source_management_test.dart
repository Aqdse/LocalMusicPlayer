import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/contracts/music_source_repository.dart';
import 'package:local_music_player/core/database/models/music_source_record.dart';
import 'package:local_music_player/core/database/repositories/drift_music_source_repository.dart';
import 'package:local_music_player/core/storage/storage_access.dart';
import 'package:local_music_player/core/storage/storage_access_result.dart';
import 'package:local_music_player/core/storage/storage_enumeration_event.dart';
import 'package:local_music_player/core/storage/storage_file_operation_result.dart';
import 'package:local_music_player/core/storage/storage_file_operations.dart';
import 'package:local_music_player/core/storage/storage_file_reader.dart';
import 'package:local_music_player/core/storage/storage_picker.dart';
import 'package:local_music_player/core/storage/storage_reader.dart';
import 'package:local_music_player/core/storage/storage_resource_ref.dart';
import 'package:local_music_player/core/storage/storage_selected_resource.dart';
import 'package:local_music_player/core/storage/storage_service.dart';
import 'package:local_music_player/features/media_library/data/default_source_management.dart';
import 'package:local_music_player/features/media_library/domain/source_management_models.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late MusicSourceRepository repository;
  late _FakeStoragePicker picker;
  late _FakeStorageAccess access;
  late DefaultSourceManagement sourceManagement;
  var nextId = 0;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_source_management_test_',
    );
    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );
    await database.customSelect('SELECT 1').get();
    repository = DriftMusicSourceRepository(database.musicSourcesDao);
    picker = _FakeStoragePicker();
    access = _FakeStorageAccess();
    nextId = 0;
    sourceManagement = DefaultSourceManagement(
      musicSourceRepository: repository,
      storageService: _FakeStorageService(picker, access),
      sourceIdGenerator: () => 'generated-${++nextId}',
      nowUtcMilliseconds: () => 123456,
    );
  });

  tearDown(() async {
    await database.close();
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<void> addExistingSource({
    MusicSourceAccessStatus accessStatus = MusicSourceAccessStatus.available,
  }) {
    return repository.addSource(
      sourceId: 'source-old',
      sourceUri: r'C:\OldMusic',
      normalizedSourceUri: r'C:\OldMusic',
      displayName: 'Old music',
      sourceType: MusicSourceType.folder,
      accessStatus: accessStatus,
      addedAt: 1000,
      platformAccessDataJson: '{"grant":"old"}',
    );
  }

  test('adds a single-file source using Storage-owned locators', () async {
    picker.nextFile = _selectedFile(
      r'C:\Music\track.flac',
      r'C:\Music\track.flac',
      displayName: 'track.flac',
      accessData: '{"grant":"file"}',
    );

    final result = await sourceManagement.addSingleFileSource();

    expect(result.outcome, SourceAddOutcome.added);
    expect(result.source!.sourceType, MediaLibrarySourceType.singleFile);
    expect(result.source!.sourceUri, r'C:\Music\track.flac');
    expect(result.source!.displayName, 'track.flac');
  });

  test(
    'maps permission-denied and not-found checks to persisted statuses',
    () async {
      access.checkStatus = StorageAccessStatus.permissionDenied;
      picker.nextFolder = _selectedFolder(r'C:\Denied', r'C:\Denied');

      final denied = await sourceManagement.addFolderSource();
      expect(
        denied.source!.accessStatus,
        MediaLibrarySourceAccessStatus.permissionDenied,
      );

      access.checkStatus = StorageAccessStatus.notFound;
      picker.nextFolder = _selectedFolder(r'C:\Missing', r'C:\Missing');

      final missing = await sourceManagement.addFolderSource();
      expect(
        missing.source!.accessStatus,
        MediaLibrarySourceAccessStatus.unavailable,
      );
    },
  );

  test(
    'does not persist a new source when Storage cannot verify access',
    () async {
      access.checkStatus = StorageAccessStatus.unknown;
      picker.nextFolder = _selectedFolder(r'C:\\Unverified', r'C:\\Unverified');

      final result = await sourceManagement.addFolderSource();

      expect(result.outcome, SourceAddOutcome.accessCouldNotBeVerified);
      expect(result.source, isNull);
      expect(await repository.getActiveSources(), isEmpty);
    },
  );

  test('adds a folder source using Storage-owned locators', () async {
    picker.nextFolder = _selectedFolder(
      r'C:\Music',
      r'C:\Music',
      accessData: '{"grant":"folder"}',
    );

    final result = await sourceManagement.addFolderSource();

    expect(result.outcome, SourceAddOutcome.added);
    expect(result.source, isNotNull);
    expect(result.source!.sourceId, 'generated-1');
    expect(result.source!.sourceUri, r'C:\Music');
    expect(result.source!.normalizedSourceUri, r'C:\Music');
    expect(result.source!.displayName, 'Music');
    expect(result.source!.sourceType, MediaLibrarySourceType.folder);
    expect(
      result.source!.accessStatus,
      MediaLibrarySourceAccessStatus.available,
    );
    expect(result.source!.addedAt, 123456);
  });

  test('returns cancelled when the picker is dismissed', () async {
    final result = await sourceManagement.addFolderSource();

    expect(result.outcome, SourceAddOutcome.cancelled);
    expect(await repository.getActiveSources(), isEmpty);
  });

  test(
    'returns a URI conflict without creating a second active source',
    () async {
      picker.nextFolder = _selectedFolder(r'C:\Music', r'C:\Music');
      await sourceManagement.addFolderSource();

      picker.nextFolder = _selectedFolder(r'C:\Music', r'C:\Music');
      final result = await sourceManagement.addFolderSource();

      expect(result.outcome, SourceAddOutcome.uriConflict);
      expect(await repository.getActiveSources(), hasLength(1));
    },
  );

  test('repick with confirmed identity updates the existing source', () async {
    await addExistingSource();
    picker.nextFolder = _selectedFolder(
      r'D:\Music',
      r'D:\Music',
      displayName: 'Renamed music',
      accessData: '{"grant":"new"}',
    );
    access.repickIdentity = StorageResourceIdentity.confirmed;
    access.checkStatus = StorageAccessStatus.permissionDenied;

    final result = await sourceManagement.repickSource('source-old');
    final record = await repository.getById('source-old');

    expect(result.outcome, SourceRepickOutcome.updatedExisting);
    expect(result.source!.sourceId, 'source-old');
    expect(
      result.source!.accessStatus,
      MediaLibrarySourceAccessStatus.permissionDenied,
    );
    expect(record!.accessStatus, MusicSourceAccessStatus.permissionDenied);
    expect(record.sourceUri, r'D:\Music');
    expect(record.normalizedSourceUri, r'D:\Music');
    expect(record.displayName, 'Renamed music');
    expect(record.platformAccessDataJson, '{"grant":"new"}');
  });

  test(
    'repick with different identity adds a new source and preserves old one',
    () async {
      await addExistingSource();
      picker.nextFolder = _selectedFolder(r'D:\Music', r'D:\Music');
      access.repickIdentity = StorageResourceIdentity.different;

      final result = await sourceManagement.repickSource('source-old');
      final oldRecord = await repository.getById('source-old');
      final active = await repository.getActiveSources();

      expect(result.outcome, SourceRepickOutcome.addedAsNewSource);
      expect(result.source!.sourceId, 'generated-1');
      expect(oldRecord!.sourceUri, r'C:\OldMusic');
      expect(active, hasLength(2));
    },
  );

  test(
    'repick does not add a different source when access is unverified',
    () async {
      await addExistingSource();
      picker.nextFolder = _selectedFolder(r'D:\\Unverified', r'D:\\Unverified');
      access.repickIdentity = StorageResourceIdentity.different;
      access.checkStatus = StorageAccessStatus.unknown;

      final result = await sourceManagement.repickSource('source-old');

      expect(
        result.outcome,
        SourceRepickOutcome.accessCouldNotBeVerified,
      );
      expect(await repository.getActiveSources(), hasLength(1));
      expect((await repository.getById('source-old'))!.sourceUri, r'C:\\OldMusic');
    },
  );

  test(
    'repick with unknown identity does not change or add a source',
    () async {
      await addExistingSource();
      picker.nextFolder = _selectedFolder(r'D:\Music', r'D:\Music');
      access.repickIdentity = StorageResourceIdentity.unknown;

      final result = await sourceManagement.repickSource('source-old');
      final oldRecord = await repository.getById('source-old');

      expect(result.outcome, SourceRepickOutcome.identityUnknown);
      expect(oldRecord!.sourceUri, r'C:\OldMusic');
      expect(await repository.getActiveSources(), hasLength(1));
    },
  );

  test(
    'restore access maps known statuses and preserves unknown status',
    () async {
      await addExistingSource(
        accessStatus: MusicSourceAccessStatus.permissionDenied,
      );
      access.restoreStatus = StorageAccessStatus.unknown;

      var source = await sourceManagement.restoreAccess('source-old');
      expect(
        source!.accessStatus,
        MediaLibrarySourceAccessStatus.permissionDenied,
      );
      expect(access.lastRestoredResource, isA<StorageFolderRef>());
      expect(access.lastRestoredResource!.locator, r'C:\OldMusic');
      expect(access.lastRestoredPlatformAccessDataJson, '{"grant":"old"}');

      access.restoreStatus = StorageAccessStatus.available;
      source = await sourceManagement.restoreAccess('source-old');
      expect(source!.accessStatus, MediaLibrarySourceAccessStatus.available);
    },
  );

  test('disable and remove operate on the Source record only', () async {
    await addExistingSource();

    expect(
      await sourceManagement.setEnabled(sourceId: 'source-old', enabled: false),
      isTrue,
    );
    expect((await repository.getById('source-old'))!.isEnabled, isFalse);

    expect(await sourceManagement.removeSource('source-old'), isTrue);
    expect((await repository.getById('source-old'))!.isDeleted, isTrue);
    expect(await repository.getActiveSources(), isEmpty);
  });
}

SelectedStorageResource _selectedFile(
  String locator,
  String normalizedLocator, {
  String displayName = 'Track',
  String? accessData,
}) {
  return SelectedStorageResource(
    resource: StorageFileRef(
      locator: locator,
      normalizedLocator: normalizedLocator,
    ),
    displayName: displayName,
    platformAccessDataJson: accessData,
  );
}

SelectedStorageResource _selectedFolder(
  String locator,
  String normalizedLocator, {
  String displayName = 'Music',
  String? accessData,
}) {
  return SelectedStorageResource(
    resource: StorageFolderRef(
      locator: locator,
      normalizedLocator: normalizedLocator,
    ),
    displayName: displayName,
    platformAccessDataJson: accessData,
  );
}

class _FakeStoragePicker implements StoragePicker {
  SelectedStorageResource? nextFolder;
  SelectedStorageResource? nextFile;

  @override
  Future<SelectedStorageResource?> pickFolder() async {
    final selected = nextFolder;
    nextFolder = null;
    return selected;
  }

  @override
  Future<SelectedStorageResource?> pickSingleFile() async {
    final selected = nextFile;
    nextFile = null;
    return selected;
  }
}

class _FakeStorageAccess implements StorageAccess {
  StorageAccessStatus checkStatus = StorageAccessStatus.available;
  StorageAccessStatus restoreStatus = StorageAccessStatus.available;
  StorageResourceRef? lastRestoredResource;
  String? lastRestoredPlatformAccessDataJson;
  StorageResourceIdentity repickIdentity = StorageResourceIdentity.confirmed;

  @override
  Future<StorageAccessResult> checkAccess(StorageResourceRef resource) async {
    return StorageAccessResult(status: checkStatus);
  }

  @override
  Future<StorageAccessResult> restoreAccess({
    required StorageResourceRef resource,
    required String? platformAccessDataJson,
  }) async {
    lastRestoredResource = resource;
    lastRestoredPlatformAccessDataJson = platformAccessDataJson;
    return StorageAccessResult(status: restoreStatus);
  }

  @override
  Future<StorageRepickResult> verifyRepickedResource({
    required StorageResourceRef previousResource,
    required StorageResourceRef selectedResource,
  }) async {
    return StorageRepickResult(
      identity: repickIdentity,
      selectedResource: selectedResource,
    );
  }
}

class _FakeStorageService implements StorageService {
  _FakeStorageService(this.picker, this.access);

  @override
  final StoragePicker picker;

  @override
  final StorageAccess access;

  @override
  StorageReader get reader => _UnusedStorageReader();

  @override
  StorageFileReader get fileReader => _UnusedStorageFileReader();

  @override
  StorageFileOperations get fileOperations => _UnusedStorageFileOperations();
}

class _UnusedStorageReader implements StorageReader {
  @override
  Stream<StorageEnumerationEvent> enumerate(StorageResourceRef resource) {
    return const Stream.empty();
  }
}

class _UnusedStorageFileReader implements StorageFileReader {
  @override
  Future<StorageFileHandle> openRead(StorageFileRef file) {
    throw UnimplementedError();
  }
}

class _UnusedStorageFileOperations implements StorageFileOperations {
  @override
  Future<StorageMoveResult> moveFile({
    required StorageFileRef source,
    required StorageFolderRef destination,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<StorageDeleteResult> deleteFile({
    required StorageFileRef file,
    StorageDeleteMode mode = StorageDeleteMode.recycleBin,
  }) {
    throw UnimplementedError();
  }
}
