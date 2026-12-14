import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/scan_repository.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/models/scan_run_record.dart';
import 'package:local_music_player/core/database/models/source_scan_state_record.dart';
import 'package:local_music_player/core/database/repositories/drift_scan_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late ScanRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_scan_repository_test_',
    );

    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );

    await database.customSelect('SELECT 1').get();

    repository = DriftScanRepository(database.sourceScanDao);

    await database.musicSourcesDao.addSource(
      sourceId: 'source-1',
      sourceUri: 'file:///music',
      normalizedSourceUri: 'file:///music',
      displayName: 'Music folder',
      sourceType: 'folder',
      accessStatus: 'available',
      addedAt: 1000,
    );
  });

  tearDown(() async {
    await database.close();

    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<void> createScan({
    String scanId = 'scan-1',
    String sourceId = 'source-1',
    ScanType scanType = ScanType.full,
    int createdAt = 2000,
  }) {
    return repository.createScanRun(
      scanId: scanId,
      sourceId: sourceId,
      scanType: scanType,
      createdAt: createdAt,
    );
  }

  test('creates and retrieves a scan run', () async {
    await createScan();

    final scan = await repository.getById('scan-1');

    expect(scan, isNotNull);
    expect(scan!.scanId, 'scan-1');
    expect(scan.sourceId, 'source-1');
    expect(scan.scanType, ScanType.full);
    expect(scan.status, ScanRunStatus.queued);
    expect(scan.startedAt, isNull);
    expect(scan.updatedAt, 2000);
    expect(scan.finishedAt, isNull);
    expect(scan.filesDiscovered, 0);
    expect(scan.filesNew, 0);
    expect(scan.filesChanged, 0);
    expect(scan.errorCount, 0);
  });

  test('supports all scan types', () async {
    await createScan(scanId: 'scan-light', scanType: ScanType.light);
    await createScan(
      scanId: 'scan-incremental',
      scanType: ScanType.incremental,
    );
    await createScan(scanId: 'scan-full', scanType: ScanType.full);

    expect((await repository.getById('scan-light'))!.scanType, ScanType.light);
    expect(
      (await repository.getById('scan-incremental'))!.scanType,
      ScanType.incremental,
    );
    expect((await repository.getById('scan-full'))!.scanType, ScanType.full);
  });

  test('returns null for a nonexistent scan', () async {
    expect(await repository.getById('missing-scan'), isNull);
  });

  test('returns scan history ordered by latest update', () async {
    await createScan(scanId: 'scan-old', createdAt: 2000);
    await createScan(scanId: 'scan-new', createdAt: 3000);

    final scans = await repository.getRunsForSource('source-1');

    expect(scans, hasLength(2));
    expect(scans[0].scanId, 'scan-new');
    expect(scans[1].scanId, 'scan-old');
  });

  test('starts a queued scan', () async {
    await createScan();

    final updated = await repository.markStarted(
      scanId: 'scan-1',
      startedAt: 3000,
    );

    final scan = await repository.getById('scan-1');

    expect(updated, isTrue);
    expect(scan!.status, ScanRunStatus.running);
    expect(scan.startedAt, 3000);
    expect(scan.updatedAt, 3000);
  });

  test('does not start a scan that is already running', () async {
    await createScan();

    await repository.markStarted(scanId: 'scan-1', startedAt: 3000);

    final updated = await repository.markStarted(
      scanId: 'scan-1',
      startedAt: 4000,
    );

    final scan = await repository.getById('scan-1');

    expect(updated, isFalse);
    expect(scan!.status, ScanRunStatus.running);
    expect(scan.startedAt, 3000);
    expect(scan.updatedAt, 3000);
  });

  test('pauses and resumes a scan', () async {
    await createScan();
    await repository.markStarted(scanId: 'scan-1', startedAt: 3000);

    final paused = await repository.pauseScan(
      scanId: 'scan-1',
      updatedAt: 4000,
    );

    var scan = await repository.getById('scan-1');

    expect(paused, isTrue);
    expect(scan!.status, ScanRunStatus.paused);
    expect(scan.updatedAt, 4000);

    final resumed = await repository.resumeScan(
      scanId: 'scan-1',
      updatedAt: 5000,
    );

    scan = await repository.getById('scan-1');

    expect(resumed, isTrue);
    expect(scan!.status, ScanRunStatus.running);
    expect(scan.startedAt, 5000);
    expect(scan.updatedAt, 5000);
  });

  test('does not pause a queued scan', () async {
    await createScan();

    final updated = await repository.pauseScan(
      scanId: 'scan-1',
      updatedAt: 3000,
    );

    expect(updated, isFalse);
    expect((await repository.getById('scan-1'))!.status, ScanRunStatus.queued);
  });

  test('does not resume a scan that is not paused', () async {
    await createScan();

    final updated = await repository.resumeScan(
      scanId: 'scan-1',
      updatedAt: 3000,
    );

    expect(updated, isFalse);
    expect((await repository.getById('scan-1'))!.status, ScanRunStatus.queued);
  });

  test('counts each normalized location once across pause and resume', () async {
    await createScan(scanType: ScanType.incremental);
    await repository.markStarted(scanId: 'scan-1', startedAt: 3000);

    expect(
      await repository.recordDiscoveredLocation(
        scanId: 'scan-1',
        normalizedUri: 'file:///music/one.flac',
        discoveredAt: 3100,
      ),
      1,
    );
    expect(
      await repository.recordDiscoveredLocation(
        scanId: 'scan-1',
        normalizedUri: 'file:///music/one.flac',
        discoveredAt: 3200,
      ),
      1,
      reason: 'A repeated observation in one attempt is not a new location.',
    );

    await repository.pauseScan(scanId: 'scan-1', updatedAt: 3300);
    expect(
      await database.customSelect(
        'SELECT COUNT(*) AS count FROM source_scan_discovered_locations',
      ).getSingle().then((row) => row.read<int>('count')),
      1,
      reason: 'Pause must preserve the durable ScanRun discovery ledger.',
    );
    await repository.resumeScan(scanId: 'scan-1', updatedAt: 3400);

    expect(
      await repository.recordDiscoveredLocation(
        scanId: 'scan-1',
        normalizedUri: 'file:///music/one.flac',
        discoveredAt: 3500,
      ),
      1,
      reason: 'Rediscovery after Resume must not increment the unique count.',
    );
    expect(
      await repository.recordDiscoveredLocation(
        scanId: 'scan-1',
        normalizedUri: 'file:///music/two.flac',
        discoveredAt: 3600,
      ),
      2,
    );

    final run = await repository.getById('scan-1');
    expect(run!.filesDiscovered, 2);
  });

  test('resets pre-ledger discovery totals when a legacy run resumes', () async {
    await createScan(scanType: ScanType.incremental);
    await repository.markStarted(scanId: 'scan-1', startedAt: 3000);
    await repository.updateProgress(
      scanId: 'scan-1',
      filesDiscovered: 7,
      filesNew: 2,
      filesChanged: 1,
      errorCount: 1,
      updatedAt: 3100,
    );
    await repository.pauseScan(scanId: 'scan-1', updatedAt: 3200);

    expect(await repository.resumeScan(scanId: 'scan-1', updatedAt: 3300), isTrue);
    expect((await repository.getById('scan-1'))!.filesDiscovered, 0);
    expect(
      await repository.recordDiscoveredLocation(
        scanId: 'scan-1',
        normalizedUri: 'file:///music/rediscovered.flac',
        discoveredAt: 3400,
      ),
      1,
      reason: 'The resumed full enumeration rebuilds the unique count.',
    );
  });

  test('resets legacy discovery totals when recovering an interrupted run', () async {
    await createScan(scanType: ScanType.incremental);
    await repository.markStarted(scanId: 'scan-1', startedAt: 3000);
    await repository.updateProgress(
      scanId: 'scan-1',
      filesDiscovered: 4,
      filesNew: 1,
      filesChanged: 0,
      errorCount: 1,
      updatedAt: 3100,
    );

    expect(await repository.recoverInterruptedRuns(updatedAt: 3200), 1);
    final recovered = await repository.getById('scan-1');
    expect(recovered!.status, ScanRunStatus.paused);
    expect(recovered.filesDiscovered, 0);
    expect(recovered.filesNew, 1);
    expect(recovered.errorCount, 1);
  });

  test('updates scan progress counters for a running scan', () async {
    await createScan();
    await repository.markStarted(scanId: 'scan-1', startedAt: 3000);

    final updated = await repository.updateProgress(
      scanId: 'scan-1',
      filesDiscovered: 120,
      filesNew: 15,
      filesChanged: 8,
      errorCount: 2,
      updatedAt: 4000,
    );

    final scan = await repository.getById('scan-1');

    expect(updated, isTrue);
    expect(scan!.filesDiscovered, 120);
    expect(scan.filesNew, 15);
    expect(scan.filesChanged, 8);
    expect(scan.errorCount, 2);
    expect(scan.updatedAt, 4000);
  });

  test('does not update progress for a queued scan', () async {
    await createScan();

    final updated = await repository.updateProgress(
      scanId: 'scan-1',
      filesDiscovered: 10,
      filesNew: 2,
      filesChanged: 1,
      errorCount: 0,
      updatedAt: 4000,
    );

    final scan = await repository.getById('scan-1');

    expect(updated, isFalse);
    expect(scan!.filesDiscovered, 0);
    expect(scan.updatedAt, 2000);
  });

  test('does not update progress for a paused scan', () async {
    await createScan();
    await repository.markStarted(scanId: 'scan-1', startedAt: 3000);
    await repository.pauseScan(scanId: 'scan-1', updatedAt: 3500);

    final updated = await repository.updateProgress(
      scanId: 'scan-1',
      filesDiscovered: 10,
      filesNew: 2,
      filesChanged: 1,
      errorCount: 0,
      updatedAt: 4000,
    );

    final scan = await repository.getById('scan-1');

    expect(updated, isFalse);
    expect(scan!.filesDiscovered, 0);
    expect(scan.updatedAt, 3500);
  });

  test('does not update progress for failed or cancelled scans', () async {
    for (final entry in [
      (ScanRunStatus.failed, 'scan-failed'),
      (ScanRunStatus.cancelled, 'scan-cancelled'),
    ]) {
      await createScan(scanId: entry.$2, scanType: ScanType.incremental);
      await repository.markStarted(scanId: entry.$2, startedAt: 3000);
      await repository.finishScan(
        scanId: entry.$2,
        status: entry.$1,
        finishedAt: 3500,
      );
      final updated = await repository.updateProgress(
        scanId: entry.$2,
        filesDiscovered: 10,
        filesNew: 2,
        filesChanged: 1,
        errorCount: 0,
        updatedAt: 4000,
      );
      final scan = await repository.getById(entry.$2);
      expect(updated, isFalse);
      expect(scan!.filesDiscovered, 0);
      expect(scan.filesNew, 0);
      expect(scan.filesChanged, 0);
      expect(scan.errorCount, 0);
      expect(scan.updatedAt, 3500);
      expect(scan.status, entry.$1);
    }
  });

  test('does not update progress for a completed scan', () async {
    await createScan(scanType: ScanType.incremental);
    await repository.markStarted(scanId: 'scan-1', startedAt: 3000);
    await repository.finishScan(
      scanId: 'scan-1',
      status: ScanRunStatus.completed,
        finishedAt:3500,
    );

    final updated = await repository.updateProgress(
      scanId: 'scan-1',
      filesDiscovered: 10,
      filesNew: 2,
      filesChanged: 1,
      errorCount: 0,
      updatedAt: 4000,
    );

    final scan = await repository.getById('scan-1');

    expect(updated, isFalse);
    expect(scan!.filesDiscovered, 0);
    expect(scan.updatedAt, 3500);
    expect(scan.status, ScanRunStatus.completed);
  });

  test('returns false when updating progress for a missing scan', () async {
    final updated = await repository.updateProgress(
      scanId: 'missing-scan',
      filesDiscovered: 10,
      filesNew: 2,
      filesChanged: 1,
      errorCount: 0,
      updatedAt: 4000,
    );

    expect(updated, isFalse);
  });

  test('finishes a running scan', () async {
    await createScan(scanType: ScanType.incremental);
    await repository.markStarted(scanId: 'scan-1', startedAt: 3000);

    final updated = await repository.finishScan(
      scanId: 'scan-1',
      status: ScanRunStatus.completed,
        finishedAt:5000,
    );

    final scan = await repository.getById('scan-1');

    expect(updated, isTrue);
    expect(scan!.status, ScanRunStatus.completed);
    expect(scan.startedAt, 3000);
    expect(scan.finishedAt, 5000);
    expect(scan.updatedAt, 5000);
  });

  test('atomically completes Light and Incremental scans with distinct timestamps', () async {
    await createScan(scanId: 'old', createdAt: 1900);
    await repository.saveScanState(sourceId: 'source-1', lastLightCheckAt: 2500, lastSuccessfulScanAt: 2600, lastFullScanAt: 2000, lastScanId: 'old', resumeCheckpoint: 'checkpoint');
    await createScan(scanId: 'light', scanType: ScanType.light);
    await repository.markStarted(scanId: 'light', startedAt: 3000);
    expect(await repository.finishNonFullScan(scanId: 'light', finishedAt: 4000), isTrue);
    var state = await repository.getStateForSource('source-1');
    expect(state!.lastLightCheckAt, 4000);
    expect(state.lastSuccessfulScanAt, 2600);
    expect(state.lastFullScanAt, 2000);
    expect(state.lastScanId, 'light');
    expect(state.resumeCheckpoint, isNull);

    await createScan(scanId: 'incremental', scanType: ScanType.incremental);
    await repository.markStarted(scanId: 'incremental', startedAt: 5000);
    expect(await repository.finishNonFullScan(scanId: 'incremental', finishedAt: 6000), isTrue);
    state = await repository.getStateForSource('source-1');
    expect(state!.lastLightCheckAt, 4000);
    expect(state.lastSuccessfulScanAt, 6000);
    expect(state.lastFullScanAt, 2000);
    expect(state.lastScanId, 'incremental');
    expect(state.resumeCheckpoint, isNull);
  });

  test('non-Full scan with errors completes without advancing successful state', () async {
    await createScan(scanType: ScanType.incremental);
    await repository.markStarted(scanId: 'scan-1', startedAt: 3000);
    await repository.updateProgress(scanId: 'scan-1', filesDiscovered: 5, filesNew: 1, filesChanged: 0, errorCount: 1, updatedAt: 4000);
    expect(await repository.finishNonFullScan(scanId: 'scan-1', finishedAt: 5000), isTrue);
    expect((await repository.getById('scan-1'))!.status, ScanRunStatus.completed);
    expect(await repository.getStateForSource('source-1'), isNull);
  });

  test('non-Full completion rejects Full Scan and unavailable Source', () async {
    await createScan();
    await repository.markStarted(scanId: 'scan-1', startedAt: 3000);
    expect(await repository.finishNonFullScan(scanId: 'scan-1', finishedAt: 5000), isFalse);
    expect((await repository.getById('scan-1'))!.status, ScanRunStatus.running);
    await createScan(scanId: 'light', scanType: ScanType.light);
    await repository.markStarted(scanId: 'light', startedAt: 3000);
    await database.musicSourcesDao.updateAccessStatus(sourceId: 'source-1', accessStatus: 'unavailable');
    expect(await repository.finishNonFullScan(scanId: 'light', finishedAt: 5000), isFalse);
    expect((await repository.getById('light'))!.status, ScanRunStatus.running);
  });

  test('rolls back non-Full completion when successful state persistence fails', () async {
    await createScan(scanType: ScanType.incremental);
    await repository.markStarted(scanId: 'scan-1', startedAt: 3000);
    await database.customStatement("CREATE TRIGGER reject_scan_state_insert BEFORE INSERT ON source_scan_state BEGIN SELECT RAISE(ABORT, 'forced state failure'); END;");
    await expectLater(repository.finishNonFullScan(scanId: 'scan-1', finishedAt: 5000), throwsA(anything));
    expect((await repository.getById('scan-1'))!.status, ScanRunStatus.running);
    expect(await repository.getStateForSource('source-1'), isNull);
  });

  test(
    'atomically completes a successful full scan and reconciles state',
    () async {
      await createScan(scanId: 'previous-scan', createdAt: 1900);
      await createScan();
      await repository.markStarted(scanId: 'scan-1', startedAt: 3000);
      await repository.saveScanState(
        sourceId: 'source-1',
        lastLightCheckAt: 2500,
        lastSuccessfulScanAt: 2600,
        lastFullScanAt: 2000,
        lastScanId: 'previous-scan',
        resumeCheckpoint: 'stale-checkpoint',
      );
      await database.audioFilesDao.createAudioFile(
        audioFileId: 'audio-1',
        createdAt: 1000,
        updatedAt: 1000,
        fileSize: 4096,
        modifiedAt: 2400,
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
          lastScanId: const Value('previous-scan'),
          presenceStatus: 'present',
        ),
      );

      final updated = await repository.finishSuccessfulFullScan(
        scanId: 'scan-1',
        coverageComplete: true,
        finishedAt:5000,
      );

      final scan = await repository.getById('scan-1');
      final state = await repository.getStateForSource('source-1');
      expect(updated, isTrue);
      expect(scan!.status, ScanRunStatus.completed);
      expect(scan.finishedAt, 5000);
      expect(state!.lastLightCheckAt, 2500);
      expect(state.lastSuccessfulScanAt, 5000);
      expect(state.lastFullScanAt, 5000);
      expect(state.lastScanId, 'scan-1');
      expect(state.resumeCheckpoint, isNull);

      final association = (await database.sourceAudioFilesDao.getForSource(
        'source-1',
      )).single;
      expect(association.presenceStatus, 'not_seen');
      expect(association.lastSeenAt, 2500);
      expect(association.lastScanId, 'previous-scan');
    },
  );

  test(
    'reconciles files against the latest complete enumeration after resume',
    () async {
      await createScan();
      await repository.markStarted(
        scanId: 'scan-1',
        startedAt: 3000,
      );

      await database.audioFilesDao.createAudioFile(
        audioFileId: 'audio-1',
        createdAt: 1000,
        updatedAt: 1000,
        fileSize: 4096,
        modifiedAt: 2400,
      );
      await database.audioFileLocationsDao.addInitialLocation(
        locationId: 'location-1',
        audioFileId: 'audio-1',
        locationUri: 'file:///music/track.flac',
        normalizedUri: 'file:///music/track.flac',
        validFrom: 1500,
      );

      // The first, incomplete enumeration physically discovered this file.
      await database.into(database.sourceAudioFiles).insert(
        SourceAudioFilesCompanion.insert(
          sourceId: 'source-1',
          audioFileId: 'audio-1',
          locationId: 'location-1',
          relativePath: const Value('track.flac'),
          firstSeenAt: 2500,
          lastSeenAt: 3500,
          presenceStatus: 'present',
        ),
      );

      // The first enumeration observed this file. The resumed attempt
      // must start with an empty observation set, regardless of timestamps.
      expect(
        await database.sourceAudioFilesDao.markDiscovered(
          scanId: 'scan-1',
          sourceId: 'source-1',
          normalizedUri: 'file:///music/track.flac',
          observedAt: 3500,
        ),
        1,
      );

      // The first enumeration is incomplete. Resume the same ScanRun;
      // the file is absent from the second, complete enumeration.
      await repository.pauseScan(
        scanId: 'scan-1',
        updatedAt: 4000,
      );
      expect(
        await repository.resumeScan(
          scanId: 'scan-1',
          updatedAt: 5000,
        ),
        isTrue,
      );

      final completed = await repository.finishSuccessfulFullScan(
        scanId: 'scan-1',
        coverageComplete: true,
        finishedAt: 6000,
      );

      expect(completed, isTrue);
      expect((await repository.getById('scan-1'))!.startedAt, 5000);

      final association = (await database.sourceAudioFilesDao.getForSource(
        'source-1',
      )).single;
      expect(
        association.presenceStatus,
        'not_seen',
        reason: 'Reconciliation must use observations from the latest '
            'complete enumeration attempt, not an earlier partial attempt.',
      );
      expect(association.lastSeenAt, 3500);
    },
  );

  test(
    'keeps a file seen in the current attempt when its timestamp is in the future',
    () async {
      await createScan();
      await repository.markStarted(scanId: 'scan-1', startedAt: 3000);
      await database.audioFilesDao.createAudioFile(
        audioFileId: 'audio-clock',
        createdAt: 1000,
        updatedAt: 1000,
        fileSize: 4096,
        modifiedAt: 2400,
      );
      await database.audioFileLocationsDao.addInitialLocation(
        locationId: 'location-clock',
        audioFileId: 'audio-clock',
        locationUri: 'file:///music/clock.flac',
        normalizedUri: 'file:///music/clock.flac',
        validFrom: 1500,
      );
      await database.into(database.sourceAudioFiles).insert(
        SourceAudioFilesCompanion.insert(
          sourceId: 'source-1',
          audioFileId: 'audio-clock',
          locationId: 'location-clock',
          firstSeenAt: 2000,
          lastSeenAt: 9000,
          presenceStatus: 'present',
        ),
      );

      // The system clock moved backwards: observedAt is lower than the
      // stored lastSeenAt and lower than the ScanRun start timestamp.
      expect(
        await database.sourceAudioFilesDao.markDiscovered(
          scanId: 'scan-1',
          sourceId: 'source-1',
          normalizedUri: 'file:///music/clock.flac',
          observedAt: 1000,
        ),
        1,
      );

      expect(
        await repository.finishSuccessfulFullScan(
          scanId: 'scan-1',
          coverageComplete: true,
          finishedAt: 10000,
        ),
        isTrue,
      );

      final association = (await database.sourceAudioFilesDao.getForSource(
        'source-1',
      )).single;
      expect(association.presenceStatus, 'present');
      expect(association.lastSeenAt, 9000);
    },
  );

  test(
    'reconciles a new file discovered before its association is registered',
    () async {
      await createScan();
      await repository.markStarted(scanId: 'scan-1', startedAt: 3000);

      expect(
        await database.sourceAudioFilesDao.markDiscovered(
          scanId: 'scan-1',
          sourceId: 'source-1',
          normalizedUri: 'file:///music/new.flac',
          observedAt: 3500,
        ),
        1,
      );

      await database.audioFilesDao.createAudioFile(
        audioFileId: 'audio-new',
        createdAt: 3500,
        updatedAt: 3500,
        fileSize: 4096,
        modifiedAt: 3400,
      );
      await database.audioFileLocationsDao.addInitialLocation(
        locationId: 'location-new',
        audioFileId: 'audio-new',
        locationUri: 'file:///music/new.flac',
        normalizedUri: 'file:///music/new.flac',
        validFrom: 3500,
      );
      await database.into(database.sourceAudioFiles).insert(
        SourceAudioFilesCompanion.insert(
          sourceId: 'source-1',
          audioFileId: 'audio-new',
          locationId: 'location-new',
          firstSeenAt: 3500,
          lastSeenAt: 3500,
          presenceStatus: 'present',
        ),
      );

      expect(
        await repository.finishSuccessfulFullScan(
          scanId: 'scan-1',
          coverageComplete: true,
          finishedAt: 5000,
        ),
        isTrue,
      );

      final association = (await database.sourceAudioFilesDao.getForSource(
        'source-1',
      )).single;
      expect(association.presenceStatus, 'present');
    },
  );

  test(
    'completes a Full Scan with per-file errors when coverage is complete',
    () async {
      await createScan();
      await repository.markStarted(scanId: 'scan-1', startedAt: 3000);
      await repository.updateProgress(
        scanId: 'scan-1',
        filesDiscovered: 5,
        filesNew: 0,
        filesChanged: 0,
        errorCount: 1,
        updatedAt: 4000,
      );

      final updated = await repository.finishSuccessfulFullScan(
        scanId: 'scan-1',
        coverageComplete: true,
        finishedAt:5000,
      );

      expect(updated, isTrue);
      expect((await repository.getById('scan-1'))!.status, ScanRunStatus.completed);
      expect((await repository.getById('scan-1'))!.errorCount, 1);
      expect((await repository.getStateForSource('source-1'))!.lastFullScanAt, 5000);
    },
  );

  test(
    'does not reconcile a Full Scan when enumeration coverage is incomplete',
    () async {
      await createScan();
      await repository.markStarted(scanId: 'scan-1', startedAt: 3000);
      expect(
        await repository.finishSuccessfulFullScan(
          scanId: 'scan-1',
          coverageComplete: false,
          finishedAt: 5000,
        ),
        isFalse,
      );
      expect((await repository.getById('scan-1'))!.status, ScanRunStatus.running);
      expect(await repository.getStateForSource('source-1'), isNull);
    },
  );

  test(
    'does not complete a paused full scan',
    () async {
      await createScan();
      await repository.markStarted(scanId: 'scan-1', startedAt: 3000);
      await repository.pauseScan(scanId: 'scan-1', updatedAt: 4000);

      expect(
        await repository.finishSuccessfulFullScan(
          scanId: 'scan-1',
          coverageComplete: true,
        finishedAt: 5000,
        ),
        isFalse,
      );
      expect(
        (await repository.getById('scan-1'))!.status,
        ScanRunStatus.paused,
      );
    },
  );

  test(
    'does not complete an incremental scan through the Full Scan operation',
    () async {
      await createScan(scanType: ScanType.incremental);
      await repository.markStarted(scanId: 'scan-1', startedAt: 3000);

      expect(
        await repository.finishSuccessfulFullScan(
          scanId: 'scan-1',
          coverageComplete: true,
        finishedAt: 5000,
        ),
        isFalse,
      );
      expect(
        (await repository.getById('scan-1'))!.status,
        ScanRunStatus.running,
      );
    },
  );

  test(
    'does not complete a Full Scan when its Source is unavailable',
    () async {
      await createScan();
      await repository.markStarted(scanId: 'scan-1', startedAt: 3000);
      await database.musicSourcesDao.updateAccessStatus(
        sourceId: 'source-1',
        accessStatus: 'unavailable',
      );

      expect(
        await repository.finishSuccessfulFullScan(
          scanId: 'scan-1',
          coverageComplete: true,
        finishedAt: 5000,
        ),
        isFalse,
      );
      expect(
        (await repository.getById('scan-1'))!.status,
        ScanRunStatus.running,
      );
      expect(await repository.getStateForSource('source-1'), isNull);
    },
  );

  test(
    'does not complete a Full Scan when its Source is soft-deleted',
    () async {
      await createScan();
      await repository.markStarted(scanId: 'scan-1', startedAt: 3000);
      await database.musicSourcesDao.softDelete(
        sourceId: 'source-1',
        deletedAt: 4000,
      );

      expect(
        await repository.finishSuccessfulFullScan(
          scanId: 'scan-1',
          coverageComplete: true,
        finishedAt: 5000,
        ),
        isFalse,
      );
      expect(
        (await repository.getById('scan-1'))!.status,
        ScanRunStatus.running,
      );
      expect(await repository.getStateForSource('source-1'), isNull);
    },
  );

  test(
    'generic finish cannot mark a full scan completed',
    () async {
      await createScan();
      await repository.markStarted(scanId: 'scan-1', startedAt: 3000);

      final updated = await repository.finishScan(
        scanId: 'scan-1',
        status: ScanRunStatus.completed,
        finishedAt: 5000,
      );

      expect(updated, isFalse);
      expect(
        (await repository.getById('scan-1'))!.status,
        ScanRunStatus.running,
      );
    },
  );

  test(
    'rolls back full scan completion when association reconciliation fails',
    () async {
      await createScan(scanId: 'previous-scan', createdAt: 1900);
      await createScan();
      await repository.markStarted(scanId: 'scan-1', startedAt: 3000);
      await database.audioFilesDao.createAudioFile(
        audioFileId: 'audio-1',
        createdAt: 1000,
        updatedAt: 1000,
        fileSize: 4096,
        modifiedAt: 2400,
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
          lastScanId: const Value('previous-scan'),
          presenceStatus: 'present',
        ),
      );
      await database.customStatement('''
        CREATE TRIGGER reject_presence_reconciliation
        BEFORE UPDATE ON source_audio_files
        BEGIN
          SELECT RAISE(ABORT, 'forced reconciliation failure');
        END;
      ''');

      await expectLater(
        repository.finishSuccessfulFullScan(
          scanId: 'scan-1',
          coverageComplete: true,
        finishedAt: 5000,
        ),
        throwsA(anything),
      );

      expect(
        (await repository.getById('scan-1'))!.status,
        ScanRunStatus.running,
      );
      expect(await repository.getStateForSource('source-1'), isNull);
      final association = (await database.sourceAudioFilesDao.getForSource(
        'source-1',
      )).single;
      expect(association.presenceStatus, 'present');
    },
  );

  test('finishes a paused scan', () async {
    await createScan();
    await repository.markStarted(scanId: 'scan-1', startedAt: 3000);
    await repository.pauseScan(scanId: 'scan-1', updatedAt: 4000);

    final updated = await repository.finishScan(
      scanId: 'scan-1',
      status: ScanRunStatus.cancelled,
        finishedAt:5000,
    );

    final scan = await repository.getById('scan-1');

    expect(updated, isTrue);
    expect(scan!.status, ScanRunStatus.cancelled);
    expect(scan.finishedAt, 5000);
  });

  test('supports all terminal statuses', () async {
    for (final entry in [
      (ScanRunStatus.completed, 'scan-completed'),
      (ScanRunStatus.failed, 'scan-failed'),
      (ScanRunStatus.cancelled, 'scan-cancelled'),
    ]) {
      await createScan(
        scanId: entry.$2,
        scanType: ScanType.incremental,
      );
      await repository.markStarted(scanId: entry.$2, startedAt: 3000);

      final updated = await repository.finishScan(
        scanId: entry.$2,
        status: entry.$1,
        finishedAt: 5000,
      );

      expect(updated, isTrue);
      expect((await repository.getById(entry.$2))!.status, entry.$1);
    }
  });

  test('rejects a non-terminal status when finishing a scan', () async {
    await createScan();

    expect(
      () => repository.finishScan(
        scanId: 'scan-1',
        status: ScanRunStatus.running,
        finishedAt: 5000,
      ),
      throwsArgumentError,
    );
  });

  test('does not finish a queued scan', () async {
    await createScan();

    final updated = await repository.finishScan(
      scanId: 'scan-1',
      status: ScanRunStatus.completed,
        finishedAt:5000,
    );

    expect(updated, isFalse);
    expect((await repository.getById('scan-1'))!.status, ScanRunStatus.queued);
  });

  test('recovers interrupted running scans through the repository', () async {
    await createScan(scanId: 'running-full');
    await repository.markStarted(scanId: 'running-full', startedAt: 3000);

    await createScan(
      scanId: 'running-incremental',
      scanType: ScanType.incremental,
    );
    await repository.markStarted(
      scanId: 'running-incremental',
      startedAt: 3100,
    );
    await repository.updateProgress(
      scanId: 'running-incremental',
      filesDiscovered: 0,
      filesNew: 3,
      filesChanged: 2,
      errorCount: 1,
      updatedAt: 4000,
    );
    // Model a current-version run: its durable ledger explains all 12
    // discovered locations, so recovery must preserve its unique count.
    for (var index = 0; index < 12; index++) {
      await repository.recordDiscoveredLocation(
        scanId: 'running-incremental',
        normalizedUri: 'file:///music/$index.flac',
        discoveredAt: 4100 + index,
      );
    }

    await createScan(scanId: 'queued');
    await createScan(scanId: 'paused');
    await repository.markStarted(scanId: 'paused', startedAt: 3200);
    await repository.pauseScan(scanId: 'paused', updatedAt: 4500);

    await createScan(
      scanId: 'cancelled',
      scanType: ScanType.incremental,
    );
    await repository.markStarted(scanId: 'cancelled', startedAt: 3300);
    await repository.finishScan(
      scanId: 'cancelled',
      status: ScanRunStatus.cancelled,
        finishedAt:5000,
    );

    final recovered = await repository.recoverInterruptedRuns(
      updatedAt: 6000,
    );

    expect(recovered, 2);

    final runningFull = await repository.getById('running-full');
    expect(runningFull!.status, ScanRunStatus.paused);
    expect(runningFull.startedAt, 3000);
    expect(runningFull.updatedAt, 6000);
    expect(runningFull.finishedAt, isNull);

    final runningIncremental = await repository.getById(
      'running-incremental',
    );
    expect(runningIncremental!.status, ScanRunStatus.paused);
    expect(runningIncremental.startedAt, 3100);
    expect(runningIncremental.updatedAt, 6000);
    expect(runningIncremental.filesDiscovered, 12);
    expect(runningIncremental.filesNew, 3);
    expect(runningIncremental.filesChanged, 2);
    expect(runningIncremental.errorCount, 1);

    final queued = await repository.getById('queued');
    expect(queued!.status, ScanRunStatus.queued);
    expect(queued.updatedAt, 2000);

    final paused = await repository.getById('paused');
    expect(paused!.status, ScanRunStatus.paused);
    expect(paused.updatedAt, 4500);

    final cancelled = await repository.getById('cancelled');
    expect(cancelled!.status, ScanRunStatus.cancelled);
    expect(cancelled.finishedAt, 5000);
  });

  test('returns null when scan state does not exist', () async {
    final state = await repository.getStateForSource('source-1');

    expect(state, isNull);
  });

  test('saves and retrieves scan state', () async {
    await createScan();

    await repository.saveScanState(
      sourceId: 'source-1',
      lastLightCheckAt: 3000,
      lastSuccessfulScanAt: 4000,
      lastFullScanAt: 3500,
      lastScanId: 'scan-1',
      resumeCheckpoint: 'folder/subfolder',
    );

    final state = await repository.getStateForSource('source-1');

    expect(state, isA<SourceScanStateRecord>());
    expect(state!.sourceId, 'source-1');
    expect(state.lastLightCheckAt, 3000);
    expect(state.lastSuccessfulScanAt, 4000);
    expect(state.lastFullScanAt, 3500);
    expect(state.lastScanId, 'scan-1');
    expect(state.resumeCheckpoint, 'folder/subfolder');
  });

  test(
    'replaces scan state as a full snapshot and clears null fields',
    () async {
      await createScan();
      await repository.saveScanState(
        sourceId: 'source-1',
        lastLightCheckAt: 3000,
        lastSuccessfulScanAt: 4000,
        lastFullScanAt: 3500,
        lastScanId: 'scan-1',
        resumeCheckpoint: 'old-checkpoint',
      );
      await repository.saveScanState(
        sourceId: 'source-1',
        lastLightCheckAt: 5000,
        lastSuccessfulScanAt: null,
        lastFullScanAt: null,
        lastScanId: null,
        resumeCheckpoint: null,
      );
      final state = await repository.getStateForSource('source-1');
      expect(state, isNotNull);
      expect(state!.lastLightCheckAt, 5000);
      expect(state.lastSuccessfulScanAt, isNull);
      expect(state.lastFullScanAt, isNull);
      expect(state.lastScanId, isNull);
      expect(state.resumeCheckpoint, isNull);
    },
  );

  test('returns false when pausing a nonexistent scan', () async {
    final updated = await repository.pauseScan(
      scanId: 'missing-scan',
      updatedAt: 5000,
    );

    expect(updated, isFalse);
  });
}
