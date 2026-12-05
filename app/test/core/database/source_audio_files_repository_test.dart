import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/source_audio_files_repository.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/models/source_audio_file_record.dart';
import 'package:local_music_player/core/database/repositories/drift_source_audio_files_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late SourceAudioFilesRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_source_audio_files_repository_test_',
    );

    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );

    await database.customSelect('SELECT 1').get();

    repository = DriftSourceAudioFilesRepository(database.sourceAudioFilesDao);
  });

  tearDown(() async {
    await database.close();

    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<void> createSource({
    String sourceId = 'source-1',
    String uri = 'file:///music',
  }) {
    return database.musicSourcesDao.addSource(
      sourceId: sourceId,
      sourceUri: uri,
      normalizedSourceUri: uri,
      displayName: sourceId,
      sourceType: 'folder',
      accessStatus: 'available',
      addedAt: 1000,
    );
  }

  Future<void> createAudioFile({String audioFileId = 'audio-file-1'}) {
    return database.audioFilesDao.createAudioFile(
      audioFileId: audioFileId,
      createdAt: 1000,
      updatedAt: 1000,
    );
  }

  Future<void> createLocation({
    String locationId = 'location-1',
    String audioFileId = 'audio-file-1',
    String uri = 'file:///music/track.flac',
  }) {
    return database.audioFileLocationsDao.addInitialLocation(
      locationId: locationId,
      audioFileId: audioFileId,
      locationUri: uri,
      normalizedUri: uri,
      validFrom: 1500,
    );
  }

  Future<void> createRunningScan({
    String scanId = 'scan-1',
    String sourceId = 'source-1',
    String scanType = 'full',
  }) async {
    await database.sourceScanDao.createScanRun(
      scanId: scanId,
      sourceId: sourceId,
      scanType: scanType,
      createdAt: 2000,
    );

    await database.sourceScanDao.markStarted(scanId: scanId, startedAt: 2100);
  }

  Future<void> completeScan({
    String scanId = 'scan-1',
    String status = 'completed',
    int finishedAt = 3000,
  }) {
    return database.sourceScanDao.finishScan(
      scanId: scanId,
      status: status,
      finishedAt: finishedAt,
    );
  }

  Future<void> recordFirstFile() async {
    await createSource();
    await createAudioFile();
    await createLocation();
    await createRunningScan();

    await repository.recordSeen(
      sourceId: 'source-1',
      audioFileId: 'audio-file-1',
      locationId: 'location-1',
      seenAt: 2500,
      scanId: 'scan-1',
      relativePath: 'track.flac',
    );
  }

  test('records an Audio File association', () async {
    await recordFirstFile();

    final associations = await repository.getForSource('source-1');

    expect(associations, hasLength(1));

    final association = associations.single;

    expect(association, isA<SourceAudioFileRecord>());
    expect(association.sourceId, 'source-1');
    expect(association.audioFileId, 'audio-file-1');
    expect(association.locationId, 'location-1');
    expect(association.relativePath, 'track.flac');
    expect(association.firstSeenAt, 2500);
    expect(association.lastSeenAt, 2500);
    expect(association.lastScanId, 'scan-1');
    expect(association.presenceStatus, SourceAudioFilePresenceStatus.present);
    expect(association.isPresent, isTrue);
  });

  test('returns an empty list for a source without associations', () async {
    await createSource();

    expect(await repository.getForSource('source-1'), isEmpty);
  });

  test('returns associations for an Audio File', () async {
    await recordFirstFile();

    final associations = await repository.getForAudioFile('audio-file-1');

    expect(associations, hasLength(1));
    expect(associations.single.sourceId, 'source-1');
    expect(associations.single.audioFileId, 'audio-file-1');
  });

  test('preserves first seen time when an association is updated', () async {
    await recordFirstFile();

    await completeScan();

    await createRunningScan(scanId: 'scan-2', scanType: 'incremental');

    await repository.recordSeen(
      sourceId: 'source-1',
      audioFileId: 'audio-file-1',
      locationId: 'location-1',
      seenAt: 3500,
      scanId: 'scan-2',
      relativePath: 'renamed-track.flac',
    );

    final association = (await repository.getForSource('source-1')).single;

    expect(association.firstSeenAt, 2500);
    expect(association.lastSeenAt, 3500);
    expect(association.lastScanId, 'scan-2');
    expect(association.relativePath, 'renamed-track.flac');
    expect(association.presenceStatus, SourceAudioFilePresenceStatus.present);
  });

  test('supports one Audio File associated with multiple sources', () async {
    await createSource();
    await createSource(sourceId: 'source-2', uri: 'file:///backup');

    await createAudioFile();
    await createLocation();

    await createRunningScan();

    await repository.recordSeen(
      sourceId: 'source-1',
      audioFileId: 'audio-file-1',
      locationId: 'location-1',
      seenAt: 2500,
      scanId: 'scan-1',
    );

    await completeScan();

    await createRunningScan(scanId: 'scan-2', sourceId: 'source-2');

    await repository.recordSeen(
      sourceId: 'source-2',
      audioFileId: 'audio-file-1',
      locationId: 'location-1',
      seenAt: 2600,
      scanId: 'scan-2',
    );

    final associations = await repository.getForAudioFile('audio-file-1');

    expect(associations, hasLength(2));
    expect(associations.map((item) => item.sourceId).toSet(), {
      'source-1',
      'source-2',
    });
  });

  test('rejects recording a historical location', () async {
    await createSource();
    await createAudioFile();
    await createLocation();
    await createRunningScan();

    await database.audioFileLocationsDao.moveToNewLocation(
      locationId: 'location-2',
      audioFileId: 'audio-file-1',
      locationUri: 'file:///music/new/track.flac',
      normalizedUri: 'file:///music/new/track.flac',
      movedAt: 3000,
    );

    await expectLater(
      repository.recordSeen(
        sourceId: 'source-1',
        audioFileId: 'audio-file-1',
        locationId: 'location-1',
        seenAt: 3500,
        scanId: 'scan-1',
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('rejects recording from an unavailable source', () async {
    await createSource();
    await createAudioFile();
    await createLocation();
    await createRunningScan();

    await database.musicSourcesDao.updateAccessStatus(
      sourceId: 'source-1',
      accessStatus: 'unavailable',
    );

    await expectLater(
      repository.recordSeen(
        sourceId: 'source-1',
        audioFileId: 'audio-file-1',
        locationId: 'location-1',
        seenAt: 2500,
        scanId: 'scan-1',
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('rejects observations earlier than the previous observation', () async {
    await recordFirstFile();

    await expectLater(
      repository.recordSeen(
        sourceId: 'source-1',
        audioFileId: 'audio-file-1',
        locationId: 'location-1',
        seenAt: 2400,
        scanId: 'scan-1',
      ),
      throwsArgumentError,
    );

    final association = (await repository.getForSource('source-1')).single;

    expect(association.firstSeenAt, 2500);
    expect(association.lastSeenAt, 2500);
  });

  test('marks associations as not seen after a successful full scan', () async {
    await recordFirstFile();

    await completeScan();

    await createRunningScan(scanId: 'scan-2');
    await completeScan(scanId: 'scan-2', finishedAt: 4000);

    final updated = await repository.markNotSeenAfterSuccessfulFullScan(
      sourceId: 'source-1',
      scanId: 'scan-2',
    );

    final association = (await repository.getForSource('source-1')).single;

    expect(updated, 1);
    expect(association.presenceStatus, SourceAudioFilePresenceStatus.notSeen);
    expect(association.isPresent, isFalse);
    expect(association.lastSeenAt, 2500);
    expect(association.lastScanId, 'scan-1');
  });

  test(
    'keeps associations observed during the current full scan present',
    () async {
      await recordFirstFile();

      await completeScan();

      await createRunningScan(scanId: 'scan-2');

      await repository.recordSeen(
        sourceId: 'source-1',
        audioFileId: 'audio-file-1',
        locationId: 'location-1',
        seenAt: 3500,
        scanId: 'scan-2',
      );

      await completeScan(scanId: 'scan-2', finishedAt: 4000);

      final updated = await repository.markNotSeenAfterSuccessfulFullScan(
        sourceId: 'source-1',
        scanId: 'scan-2',
      );

      final association = (await repository.getForSource('source-1')).single;

      expect(updated, 0);
      expect(association.presenceStatus, SourceAudioFilePresenceStatus.present);
      expect(association.lastSeenAt, 3500);
      expect(association.lastScanId, 'scan-2');
    },
  );

  test(
    'rejects marking associations unseen after an incremental scan',
    () async {
      await recordFirstFile();

      await completeScan();

      await createRunningScan(scanId: 'scan-2', scanType: 'incremental');

      await completeScan(scanId: 'scan-2', finishedAt: 4000);

      await expectLater(
        repository.markNotSeenAfterSuccessfulFullScan(
          sourceId: 'source-1',
          scanId: 'scan-2',
        ),
        throwsA(isA<StateError>()),
      );

      final association = (await repository.getForSource('source-1')).single;

      expect(association.presenceStatus, SourceAudioFilePresenceStatus.present);
    },
  );

  test(
    'rejects marking associations unseen after a scan with errors',
    () async {
      await recordFirstFile();

      await completeScan();

      await createRunningScan(scanId: 'scan-2');

      await database.sourceScanDao.updateProgress(
        scanId: 'scan-2',
        filesDiscovered: 0,
        filesNew: 0,
        filesChanged: 0,
        errorCount: 1,
        updatedAt: 3500,
      );

      await completeScan(scanId: 'scan-2', finishedAt: 4000);

      await expectLater(
        repository.markNotSeenAfterSuccessfulFullScan(
          sourceId: 'source-1',
          scanId: 'scan-2',
        ),
        throwsA(isA<StateError>()),
      );
    },
  );

  test('rejects marking associations unseen while scan is running', () async {
    await recordFirstFile();

    await expectLater(
      repository.markNotSeenAfterSuccessfulFullScan(
        sourceId: 'source-1',
        scanId: 'scan-1',
      ),
      throwsA(isA<StateError>()),
    );
  });

  test(
    'rejects marking associations unseen for an unavailable source',
    () async {
      await recordFirstFile();

      await completeScan();

      await database.musicSourcesDao.updateAccessStatus(
        sourceId: 'source-1',
        accessStatus: 'unavailable',
      );

      await expectLater(
        repository.markNotSeenAfterSuccessfulFullScan(
          sourceId: 'source-1',
          scanId: 'scan-1',
        ),
        throwsA(isA<StateError>()),
      );
    },
  );

  test(
    'rejects marking associations unseen for a soft-deleted source',
    () async {
      await recordFirstFile();

      await completeScan();

      await database.musicSourcesDao.softDelete(
        sourceId: 'source-1',
        deletedAt: 3500,
      );

      await expectLater(
        repository.markNotSeenAfterSuccessfulFullScan(
          sourceId: 'source-1',
          scanId: 'scan-1',
        ),
        throwsA(isA<StateError>()),
      );
    },
  );
}
