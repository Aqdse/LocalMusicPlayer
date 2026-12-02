import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_source_audio_files_test_',
    );

    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );

    await database.customSelect('SELECT 1').get();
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

  test('records an Audio File Object found in a source', () async {
    await createSource();
    await createAudioFile();
    await createLocation();
    await createRunningScan();

    await database.sourceAudioFilesDao.recordSeen(
      sourceId: 'source-1',
      audioFileId: 'audio-file-1',
      locationId: 'location-1',
      seenAt: 2500,
      scanId: 'scan-1',
      relativePath: 'track.flac',
    );

    final associations = await database.sourceAudioFilesDao.getForSource(
      'source-1',
    );

    expect(associations, hasLength(1));

    final association = associations.single;

    expect(association.sourceId, 'source-1');
    expect(association.audioFileId, 'audio-file-1');
    expect(association.locationId, 'location-1');
    expect(association.relativePath, 'track.flac');
    expect(association.firstSeenAt, 2500);
    expect(association.lastSeenAt, 2500);
    expect(association.lastScanId, 'scan-1');
    expect(association.presenceStatus, 'present');
  });

  test('does not record a historical location as currently present', () async {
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
      database.sourceAudioFilesDao.recordSeen(
        sourceId: 'source-1',
        audioFileId: 'audio-file-1',
        locationId: 'location-1',
        seenAt: 3500,
        scanId: 'scan-1',
      ),
      throwsA(isA<StateError>()),
    );

    await database.sourceAudioFilesDao.recordSeen(
      sourceId: 'source-1',
      audioFileId: 'audio-file-1',
      locationId: 'location-2',
      seenAt: 3600,
      scanId: 'scan-1',
    );

    final associations = await database.sourceAudioFilesDao.getForSource(
      'source-1',
    );

    expect(associations, hasLength(1));
    expect(associations.single.locationId, 'location-2');
    expect(associations.single.presenceStatus, 'present');

    final history = await database.audioFileLocationsDao.getLocationHistory(
      'audio-file-1',
    );

    expect(history, hasLength(2));
    expect(history[0].isCurrent, 0);
    expect(history[1].isCurrent, 1);
  });

  test(
    'preserves first seen time when an existing association is updated',
    () async {
      await createSource();
      await createAudioFile();
      await createLocation();

      await createRunningScan();

      await database.sourceAudioFilesDao.recordSeen(
        sourceId: 'source-1',
        audioFileId: 'audio-file-1',
        locationId: 'location-1',
        seenAt: 2500,
        scanId: 'scan-1',
        relativePath: 'old-name.flac',
      );

      await completeScan();

      await createRunningScan(scanId: 'scan-2', scanType: 'incremental');

      await database.sourceAudioFilesDao.recordSeen(
        sourceId: 'source-1',
        audioFileId: 'audio-file-1',
        locationId: 'location-1',
        seenAt: 3500,
        scanId: 'scan-2',
        relativePath: 'new-name.flac',
      );

      final associations = await database.sourceAudioFilesDao.getForSource(
        'source-1',
      );

      expect(associations, hasLength(1));
      expect(associations.single.firstSeenAt, 2500);
      expect(associations.single.lastSeenAt, 3500);
      expect(associations.single.lastScanId, 'scan-2');
      expect(associations.single.relativePath, 'new-name.flac');
      expect(associations.single.presenceStatus, 'present');
    },
  );

  test(
    'one Audio File Object can be associated with multiple sources',
    () async {
      await createSource();
      await createSource(sourceId: 'source-2', uri: 'file:///backup');

      await createAudioFile();
      await createLocation();

      await createRunningScan();

      await database.sourceAudioFilesDao.recordSeen(
        sourceId: 'source-1',
        audioFileId: 'audio-file-1',
        locationId: 'location-1',
        seenAt: 2500,
        scanId: 'scan-1',
      );

      await completeScan();

      await createRunningScan(scanId: 'scan-2', sourceId: 'source-2');

      await database.sourceAudioFilesDao.recordSeen(
        sourceId: 'source-2',
        audioFileId: 'audio-file-1',
        locationId: 'location-1',
        seenAt: 2600,
        scanId: 'scan-2',
      );

      final associations = await database.sourceAudioFilesDao.getForAudioFile(
        'audio-file-1',
      );

      expect(associations, hasLength(2));
      expect(associations.map((item) => item.sourceId).toSet(), {
        'source-1',
        'source-2',
      });

      final audioFiles = await database.audioFilesDao.getUnassigned();

      expect(audioFiles, hasLength(1));
    },
  );

  test(
    'does not record a file during a scan belonging to another source',
    () async {
      await createSource();
      await createSource(sourceId: 'source-2', uri: 'file:///backup');

      await createAudioFile();
      await createLocation();

      await createRunningScan(sourceId: 'source-2');

      await expectLater(
        database.sourceAudioFilesDao.recordSeen(
          sourceId: 'source-1',
          audioFileId: 'audio-file-1',
          locationId: 'location-1',
          seenAt: 2500,
          scanId: 'scan-1',
        ),
        throwsA(isA<StateError>()),
      );

      final associations = await database.sourceAudioFilesDao.getForSource(
        'source-1',
      );

      expect(associations, isEmpty);
    },
  );

  test('does not record files when source is unavailable', () async {
    await createSource();
    await createAudioFile();
    await createLocation();
    await createRunningScan();

    await database.musicSourcesDao.updateAccessStatus(
      sourceId: 'source-1',
      accessStatus: 'unavailable',
    );

    await expectLater(
      database.sourceAudioFilesDao.recordSeen(
        sourceId: 'source-1',
        audioFileId: 'audio-file-1',
        locationId: 'location-1',
        seenAt: 2500,
        scanId: 'scan-1',
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('marks unseen associations after a successful full scan', () async {
    await createSource();
    await createAudioFile();
    await createLocation();
    await createRunningScan();

    await database.sourceAudioFilesDao.recordSeen(
      sourceId: 'source-1',
      audioFileId: 'audio-file-1',
      locationId: 'location-1',
      seenAt: 2500,
      scanId: 'scan-1',
    );

    await completeScan();

    await createRunningScan(scanId: 'scan-2', scanType: 'full');

    await completeScan(scanId: 'scan-2', finishedAt: 4000);

    final updated = await database.sourceAudioFilesDao
        .markNotSeenAfterSuccessfulFullScan(
          sourceId: 'source-1',
          scanId: 'scan-2',
        );

    final associations = await database.sourceAudioFilesDao.getForSource(
      'source-1',
    );

    expect(updated, 1);
    expect(associations.single.presenceStatus, 'not_seen');
    expect(associations.single.lastSeenAt, 2500);
    expect(associations.single.lastScanId, 'scan-1');
  });

  test('does not mark files unseen after an incremental scan', () async {
    await createSource();
    await createAudioFile();
    await createLocation();
    await createRunningScan();

    await database.sourceAudioFilesDao.recordSeen(
      sourceId: 'source-1',
      audioFileId: 'audio-file-1',
      locationId: 'location-1',
      seenAt: 2500,
      scanId: 'scan-1',
    );

    await completeScan();

    await createRunningScan(scanId: 'scan-2', scanType: 'incremental');

    await completeScan(scanId: 'scan-2', finishedAt: 4000);

    await expectLater(
      database.sourceAudioFilesDao.markNotSeenAfterSuccessfulFullScan(
        sourceId: 'source-1',
        scanId: 'scan-2',
      ),
      throwsA(isA<StateError>()),
    );

    final associations = await database.sourceAudioFilesDao.getForSource(
      'source-1',
    );

    expect(associations.single.presenceStatus, 'present');
  });

  test('does not mark files unseen after a full scan with errors', () async {
    await createSource();
    await createAudioFile();
    await createLocation();
    await createRunningScan();

    await database.sourceAudioFilesDao.recordSeen(
      sourceId: 'source-1',
      audioFileId: 'audio-file-1',
      locationId: 'location-1',
      seenAt: 2500,
      scanId: 'scan-1',
    );

    await completeScan();

    await createRunningScan(scanId: 'scan-2', scanType: 'full');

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
      database.sourceAudioFilesDao.markNotSeenAfterSuccessfulFullScan(
        sourceId: 'source-1',
        scanId: 'scan-2',
      ),
      throwsA(isA<StateError>()),
    );

    final associations = await database.sourceAudioFilesDao.getForSource(
      'source-1',
    );

    expect(associations.single.presenceStatus, 'present');
  });

  test(
    'does not mark files unseen while a full scan is still running',
    () async {
      await createSource();
      await createAudioFile();
      await createLocation();
      await createRunningScan();

      await database.sourceAudioFilesDao.recordSeen(
        sourceId: 'source-1',
        audioFileId: 'audio-file-1',
        locationId: 'location-1',
        seenAt: 2500,
        scanId: 'scan-1',
      );

      await expectLater(
        database.sourceAudioFilesDao.markNotSeenAfterSuccessfulFullScan(
          sourceId: 'source-1',
          scanId: 'scan-1',
        ),
        throwsA(isA<StateError>()),
      );

      final associations = await database.sourceAudioFilesDao.getForSource(
        'source-1',
      );

      expect(associations.single.presenceStatus, 'present');
    },
  );

  test('rejects observations earlier than the previous observation', () async {
    await createSource();
    await createAudioFile();
    await createLocation();
    await createRunningScan();

    await database.sourceAudioFilesDao.recordSeen(
      sourceId: 'source-1',
      audioFileId: 'audio-file-1',
      locationId: 'location-1',
      seenAt: 2500,
      scanId: 'scan-1',
    );

    await expectLater(
      database.sourceAudioFilesDao.recordSeen(
        sourceId: 'source-1',
        audioFileId: 'audio-file-1',
        locationId: 'location-1',
        seenAt: 2400,
        scanId: 'scan-1',
      ),
      throwsArgumentError,
    );

    final associations = await database.sourceAudioFilesDao.getForSource(
      'source-1',
    );

    expect(associations.single.firstSeenAt, 2500);
    expect(associations.single.lastSeenAt, 2500);
  });

  test('does not mark files unseen when source is unavailable', () async {
    await createSource();
    await createAudioFile();
    await createLocation();
    await createRunningScan();

    await database.sourceAudioFilesDao.recordSeen(
      sourceId: 'source-1',
      audioFileId: 'audio-file-1',
      locationId: 'location-1',
      seenAt: 2500,
      scanId: 'scan-1',
    );

    await completeScan();

    await database.musicSourcesDao.updateAccessStatus(
      sourceId: 'source-1',
      accessStatus: 'unavailable',
    );

    await expectLater(
      database.sourceAudioFilesDao.markNotSeenAfterSuccessfulFullScan(
        sourceId: 'source-1',
        scanId: 'scan-1',
      ),
      throwsA(isA<StateError>()),
    );

    final associations = await database.sourceAudioFilesDao.getForSource(
      'source-1',
    );

    expect(associations.single.presenceStatus, 'present');
  });

  test('does not mark files unseen when source is soft-deleted', () async {
    await createSource();
    await createAudioFile();
    await createLocation();
    await createRunningScan();

    await database.sourceAudioFilesDao.recordSeen(
      sourceId: 'source-1',
      audioFileId: 'audio-file-1',
      locationId: 'location-1',
      seenAt: 2500,
      scanId: 'scan-1',
    );

    await completeScan();

    await database.musicSourcesDao.softDelete(
      sourceId: 'source-1',
      deletedAt: 3500,
    );

    await expectLater(
      database.sourceAudioFilesDao.markNotSeenAfterSuccessfulFullScan(
        sourceId: 'source-1',
        scanId: 'scan-1',
      ),
      throwsA(isA<StateError>()),
    );

    final associations = await database.sourceAudioFilesDao.getForSource(
      'source-1',
    );

    expect(associations.single.presenceStatus, 'present');
  });
}
