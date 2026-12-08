import 'dart:io';

import 'package:drift/drift.dart';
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

  Future<void> createSource() {
    return database.musicSourcesDao.addSource(
      sourceId: 'source-1',
      sourceUri: 'file:///music',
      normalizedSourceUri: 'file:///music',
      displayName: 'Music',
      sourceType: 'folder',
      accessStatus: 'available',
      addedAt: 1000,
    );
  }

  Future<void> createRunningScan({
    String scanId = 'scan-1',
    String scanType = 'full',
  }) async {
    await database.sourceScanDao.createScanRun(
      scanId: scanId,
      sourceId: 'source-1',
      scanType: scanType,
      createdAt: 2000,
    );
    await database.sourceScanDao.markStarted(
      scanId: scanId,
      startedAt: 2100,
    );
  }

  Future<void> completeScan({
    String scanId = 'scan-1',
    int finishedAt = 3000,
  }) {
    return database.sourceScanDao.finishScan(
      scanId: scanId,
      status: 'completed',
      finishedAt: finishedAt,
    );
  }

  Future<void> seedAssociation() async {
    await createSource();
    await createRunningScan();
    await database.audioFilesDao.createAudioFile(
      audioFileId: 'audio-1',
      createdAt: 1000,
      updatedAt: 1000,
    );
    await database.audioFileLocationsDao.addInitialLocation(
      locationId: 'location-1',
      audioFileId: 'audio-1',
      locationUri: 'file:///music/track.flac',
      normalizedUri: 'file:///music/track.flac',
      validFrom: 1500,
    );
    await database.into(database.sourceAudioFiles).insert(
      SourceAudioFilesCompanion.insert(
        sourceId: 'source-1',
        audioFileId: 'audio-1',
        locationId: 'location-1',
        relativePath: const Value('track.flac'),
        firstSeenAt: 2500,
        lastSeenAt: 2500,
        lastScanId: const Value('scan-1'),
        presenceStatus: 'present',
      ),
    );
  }

  test('marks unseen associations after a successful full scan', () async {
    await seedAssociation();
    await completeScan();
    await createRunningScan(scanId: 'scan-2');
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
    await seedAssociation();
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
    final association = (await database.sourceAudioFilesDao.getForSource(
      'source-1',
    )).single;
    expect(association.presenceStatus, 'present');
  });

  test('does not mark files unseen after a full scan with errors', () async {
    await seedAssociation();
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
      database.sourceAudioFilesDao.markNotSeenAfterSuccessfulFullScan(
        sourceId: 'source-1',
        scanId: 'scan-2',
      ),
      throwsA(isA<StateError>()),
    );
    final association = (await database.sourceAudioFilesDao.getForSource(
      'source-1',
    )).single;
    expect(association.presenceStatus, 'present');
  });

  test('does not mark files unseen while the full scan is running', () async {
    await seedAssociation();

    await expectLater(
      database.sourceAudioFilesDao.markNotSeenAfterSuccessfulFullScan(
        sourceId: 'source-1',
        scanId: 'scan-1',
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('does not mark files unseen when source is unavailable', () async {
    await seedAssociation();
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
  });

  test('does not mark files unseen when source is soft-deleted', () async {
    await seedAssociation();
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
  });
}
