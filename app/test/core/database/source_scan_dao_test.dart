import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_source_scan_dao_test_',
    );

    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );

    await database.customSelect('SELECT 1').get();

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
    String scanType = 'full',
    int createdAt = 2000,
  }) async {
    await database.sourceScanDao.createScanRun(
      scanId: scanId,
      sourceId: sourceId,
      scanType: scanType,
      createdAt: createdAt,
    );
  }

  Future<void> seedAssociation({
    required String audioFileId,
    required String locationId,
    required String uri,
    int lastSeenAt = 1500,
  }) async {
    await database.customStatement("""
      INSERT INTO audio_files (
        audio_file_id, file_size, modified_at, format, codec,
        duration_ms, bitrate, sample_rate, channels, bit_depth,
        created_at, updated_at
      ) VALUES (?, 2048, 1200, 'flac', 'flac', 180000, 900000,
                44100, 2, 24, 1000, 1000)
    """, [audioFileId]);
    await database.customStatement("""
      INSERT INTO audio_file_locations (
        location_id, audio_file_id, location_uri, normalized_uri,
        is_current, valid_from
      ) VALUES (?, ?, ?, ?, 1, 1000)
    """, [locationId, audioFileId, uri, uri]);
    await database.customStatement("""
      INSERT INTO source_audio_files (
        source_id, audio_file_id, location_id, first_seen_at,
        last_seen_at, last_scan_id, presence_status
      ) VALUES ('source-1', ?, ?, 1000, ?, NULL, 'present')
    """, [audioFileId, locationId, lastSeenAt]);
  }

  test('creates and retrieves a scan run', () async {
    await createScan();

    final scan = await database.sourceScanDao.getById('scan-1');

    expect(scan, isNotNull);
    expect(scan!.sourceId, 'source-1');
    expect(scan.scanType, 'full');
    expect(scan.status, 'queued');
    expect(scan.updatedAt, 2000);
    expect(scan.startedAt, isNull);
    expect(scan.finishedAt, isNull);
    expect(scan.filesDiscovered, 0);
    expect(scan.filesNew, 0);
    expect(scan.filesChanged, 0);
    expect(scan.errorCount, 0);
  });

  test('counts distinct Track IDs registered by one ScanRun', () async {
    await createScan(scanId: 'scan-1');
    await createScan(scanId: 'scan-2');

    await database.customStatement(
      "INSERT INTO tracks (track_id, created_at, updated_at) VALUES "
      "('track-a', 1000, 1000), ('track-b', 1000, 1000)",
    );

    await seedAssociation(
      audioFileId: 'audio-1',
      locationId: 'location-1',
      uri: 'file:///music/one.flac',
    );
    await seedAssociation(
      audioFileId: 'audio-2',
      locationId: 'location-2',
      uri: 'file:///music/two.flac',
    );
    await seedAssociation(
      audioFileId: 'audio-3',
      locationId: 'location-3',
      uri: 'file:///music/three.flac',
    );
    await seedAssociation(
      audioFileId: 'audio-4',
      locationId: 'location-4',
      uri: 'file:///music/four.flac',
    );
    // An association without a resolved Track ID must not inflate the count.
    await seedAssociation(
      audioFileId: 'audio-5',
      locationId: 'location-5',
      uri: 'file:///music/unresolved.flac',
    );

    await database.customStatement(
      "UPDATE audio_files SET track_id = 'track-a' "
      "WHERE audio_file_id IN ('audio-1', 'audio-2')",
    );
    await database.customStatement(
      "UPDATE audio_files SET track_id = 'track-b' "
      "WHERE audio_file_id IN ('audio-3', 'audio-4')",
    );
    await database.customStatement(
      "UPDATE source_audio_files SET last_scan_id = 'scan-1' "
      "WHERE audio_file_id IN ('audio-1', 'audio-2', 'audio-3', 'audio-5')",
    );
    await database.customStatement(
      "UPDATE source_audio_files SET last_scan_id = 'scan-2' "
      "WHERE audio_file_id = 'audio-4'",
    );

    expect(
      await database.sourceScanDao.countDistinctTracksForScan('scan-1'),
      2,
    );
    expect(
      await database.sourceScanDao.countDistinctTracksForScan('scan-2'),
      1,
    );
    expect(
      await database.sourceScanDao.countDistinctTracksForScan('missing-scan'),
      0,
    );
  });

  test('returns scan history ordered by latest update', () async {
    await createScan(scanId: 'scan-old', createdAt: 2000);

    await createScan(scanId: 'scan-new', createdAt: 3000);

    final scans = await database.sourceScanDao.getRunsForSource('source-1');

    expect(scans, hasLength(2));
    expect(scans[0].scanId, 'scan-new');
    expect(scans[1].scanId, 'scan-old');
  });

  test('starts a scan run', () async {
    await createScan();

    final updated = await database.sourceScanDao.markStarted(
      scanId: 'scan-1',
      startedAt: 3000,
    );

    final scan = await database.sourceScanDao.getById('scan-1');

    expect(updated, 1);
    expect(scan!.status, 'running');
    expect(scan.startedAt, 3000);
    expect(scan.updatedAt, 3000);
  });

  test('does not start a scan that is already running', () async {
    await createScan();

    await database.sourceScanDao.markStarted(scanId: 'scan-1', startedAt: 3000);

    final updated = await database.sourceScanDao.markStarted(
      scanId: 'scan-1',
      startedAt: 4000,
    );

    final scan = await database.sourceScanDao.getById('scan-1');

    expect(updated, 0);
    expect(scan!.status, 'running');
    expect(scan.startedAt, 3000);
    expect(scan.updatedAt, 3000);
  });

  test('pauses and resumes a scan run', () async {
    await createScan();

    await database.sourceScanDao.markStarted(scanId: 'scan-1', startedAt: 3000);

    final paused = await database.sourceScanDao.pauseScan(
      scanId: 'scan-1',
      updatedAt: 4000,
    );

    var scan = await database.sourceScanDao.getById('scan-1');

    expect(paused, 1);
    expect(scan!.status, 'paused');
    expect(scan.updatedAt, 4000);

    final resumed = await database.sourceScanDao.resumeScan(
      scanId: 'scan-1',
      updatedAt: 5000,
    );

    scan = await database.sourceScanDao.getById('scan-1');

    expect(resumed, 1);
    expect(scan!.status, 'running');
    expect(scan.startedAt, 5000);
    expect(scan.updatedAt, 5000);
  });

  test(
    'Full Scan Resume reconciles files seen only by the earlier attempt',
    () async {
      await createScan();
      await database.sourceScanDao.markStarted(
        scanId: 'scan-1',
        startedAt: 2000,
      );

      await database.customStatement("""
        INSERT INTO audio_files (
          audio_file_id, file_size, modified_at, format, codec,
          duration_ms, bitrate, sample_rate, channels, bit_depth,
          created_at, updated_at
        ) VALUES (
          'audio-resume', 4096, 2500, 'flac', 'flac',
          180000, 900000, 44100, 2, 24, 1500, 1500
        )
      """);
      await database.customStatement("""
        INSERT INTO audio_file_locations (
          location_id, audio_file_id, location_uri, normalized_uri,
          is_current, valid_from
        ) VALUES (
          'location-resume', 'audio-resume',
          'file:///music/previously-seen.flac',
          'file:///music/previously-seen.flac', 1, 1600
        )
      """);
      await database.customStatement("""
        INSERT INTO source_audio_files (
          source_id, audio_file_id, location_id, first_seen_at,
          last_seen_at, last_scan_id, presence_status
        ) VALUES (
          'source-1', 'audio-resume', 'location-resume',
          1600, 1700, 'scan-1', 'present'
        )
      """);

      // Attempt 1 observed the file, then was paused. Its observation must
      // not count as evidence for the fresh enumeration attempt after Resume.
      expect(
        await database.sourceAudioFilesDao.markDiscovered(
          scanId: 'scan-1',
          sourceId: 'source-1',
          normalizedUri: 'file:///music/previously-seen.flac',
          observedAt: 4500,
        ),
        1,
      );
      await database.sourceScanDao.pauseScan(
        scanId: 'scan-1',
        updatedAt: 4600,
      );
      await database.sourceScanDao.resumeScan(
        scanId: 'scan-1',
        updatedAt: 5000,
      );

      final resumedRun = await database.sourceScanDao.getById('scan-1');
      expect(resumedRun!.startedAt, 5000);

      // The resumed full enumeration completes without discovering this URI.
      expect(
        await database.sourceScanDao.finishSuccessfulFullScan(
          scanId: 'scan-1',
          coverageComplete: true,
          finishedAt: 6000,
        ),
        isTrue,
      );

      final association = await database.customSelect(
        """
        SELECT presence_status, last_seen_at
        FROM source_audio_files
        WHERE source_id = 'source-1'
          AND audio_file_id = 'audio-resume'
        """,
      ).getSingle();
      expect(association.read<String>('presence_status'), 'not_seen');
      // This timestamp is newer than the resumed attempt's start time. It
      // must not override the attempt-scoped observation set.
      expect(association.read<int>('last_seen_at'), 4500);
    },
  );

  test('does not pause a queued scan', () async {
    await createScan();

    final updated = await database.sourceScanDao.pauseScan(
      scanId: 'scan-1',
      updatedAt: 3000,
    );

    final scan = await database.sourceScanDao.getById('scan-1');

    expect(updated, 0);
    expect(scan!.status, 'queued');
    expect(scan.updatedAt, 2000);
  });

  test('does not resume a scan that is not paused', () async {
    await createScan();

    final updated = await database.sourceScanDao.resumeScan(
      scanId: 'scan-1',
      updatedAt: 3000,
    );

    final scan = await database.sourceScanDao.getById('scan-1');

    expect(updated, 0);
    expect(scan!.status, 'queued');
    expect(scan.updatedAt, 2000);
  });

  test('does not update progress for a queued scan', () async {
    await createScan();

    final updated = await database.sourceScanDao.updateProgress(
      scanId: 'scan-1',
      filesDiscovered: 120,
      filesNew: 15,
      filesChanged: 8,
      errorCount: 2,
      updatedAt: 4000,
    );

    final scan = await database.sourceScanDao.getById('scan-1');

    expect(updated, 0);
    expect(scan!.status, 'queued');
    expect(scan.filesDiscovered, 0);
    expect(scan.filesNew, 0);
    expect(scan.filesChanged, 0);
    expect(scan.errorCount, 0);
    expect(scan.updatedAt, 2000);
  });

  test('does not update progress unless the scan is running', () async {
    await createScan(scanId: 'scan-paused');
    await database.sourceScanDao.markStarted(
      scanId: 'scan-paused',
      startedAt: 3000,
    );
    await database.sourceScanDao.pauseScan(
      scanId: 'scan-paused',
      updatedAt: 3500,
    );

    for (final status in ['completed', 'failed', 'cancelled']) {
      final scanId = 'scan-$status';
      await createScan(
        scanId: scanId,
        scanType: status == 'completed' ? 'incremental' : 'full',
      );
      await database.sourceScanDao.markStarted(scanId: scanId, startedAt: 3000);
      await database.sourceScanDao.finishScan(
        scanId: scanId,
        status: status,
        finishedAt: 3500,
      );
    }

    for (final scanId in [
      'scan-paused',
      'scan-completed',
      'scan-failed',
      'scan-cancelled',
    ]) {
      final updated = await database.sourceScanDao.updateProgress(
        scanId: scanId,
        filesDiscovered: 120,
        filesNew: 15,
        filesChanged: 8,
        errorCount: 2,
        updatedAt: 4000,
      );
      final scan = await database.sourceScanDao.getById(scanId);
      expect(updated, 0, reason: scanId);
      expect(scan!.filesDiscovered, 0, reason: scanId);
      expect(scan.filesNew, 0, reason: scanId);
      expect(scan.filesChanged, 0, reason: scanId);
      expect(scan.errorCount, 0, reason: scanId);
      expect(scan.updatedAt, 3500, reason: scanId);
    }
  });

  test('updates scan progress counters', () async {
    await createScan();
    await database.sourceScanDao.markStarted(scanId: 'scan-1', startedAt: 3000);

    final updated = await database.sourceScanDao.updateProgress(
      scanId: 'scan-1',
      filesDiscovered: 120,
      filesNew: 15,
      filesChanged: 8,
      errorCount: 2,
      updatedAt: 4000,
    );

    final scan = await database.sourceScanDao.getById('scan-1');

    expect(updated, 1);
    expect(scan!.filesDiscovered, 120);
    expect(scan.filesNew, 15);
    expect(scan.filesChanged, 8);
    expect(scan.errorCount, 2);
    expect(scan.updatedAt, 4000);
  });

  test('finishes a running non-full scan run', () async {
    await createScan(scanType: 'incremental');

    await database.sourceScanDao.markStarted(scanId: 'scan-1', startedAt: 3000);

    final updated = await database.sourceScanDao.finishScan(
      scanId: 'scan-1',
      status: 'completed',
      finishedAt: 5000,
    );

    final scan = await database.sourceScanDao.getById('scan-1');

    expect(updated, 1);
    expect(scan!.status, 'completed');
    expect(scan.startedAt, 3000);
    expect(scan.finishedAt, 5000);
    expect(scan.updatedAt, 5000);
  });

  test('finishes a paused scan run', () async {
    await createScan();

    await database.sourceScanDao.markStarted(scanId: 'scan-1', startedAt: 3000);

    await database.sourceScanDao.pauseScan(scanId: 'scan-1', updatedAt: 4000);

    final updated = await database.sourceScanDao.finishScan(
      scanId: 'scan-1',
      status: 'cancelled',
      finishedAt: 5000,
    );

    final scan = await database.sourceScanDao.getById('scan-1');

    expect(updated, 1);
    expect(scan!.status, 'cancelled');
    expect(scan.startedAt, 3000);
    expect(scan.finishedAt, 5000);
    expect(scan.updatedAt, 5000);
  });

  test('does not finish a queued scan', () async {
    await createScan();

    final updated = await database.sourceScanDao.finishScan(
      scanId: 'scan-1',
      status: 'completed',
      finishedAt: 5000,
    );

    final scan = await database.sourceScanDao.getById('scan-1');

    expect(updated, 0);
    expect(scan!.status, 'queued');
    expect(scan.finishedAt, isNull);
    expect(scan.updatedAt, 2000);
  });

  test('rejects a non-terminal status when finishing a scan', () async {
    await createScan();

    await database.sourceScanDao.markStarted(scanId: 'scan-1', startedAt: 3000);

    expect(
      () => database.sourceScanDao.finishScan(
        scanId: 'scan-1',
        status: 'running',
        finishedAt: 5000,
      ),
      throwsArgumentError,
    );
  });

  test('returns null when scan state does not exist', () async {
    final state = await database.sourceScanDao.getStateForSource('source-1');

    expect(state, isNull);
  });

  test('saves and retrieves scan state', () async {
    await createScan();

    await database.sourceScanDao.saveScanState(
      sourceId: 'source-1',
      lastLightCheckAt: 3000,
      lastSuccessfulScanAt: 4000,
      lastFullScanAt: 3500,
      lastScanId: 'scan-1',
      resumeCheckpoint: 'folder/subfolder',
    );

    final state = await database.sourceScanDao.getStateForSource('source-1');

    expect(state, isNotNull);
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
      await database.sourceScanDao.saveScanState(
        sourceId: 'source-1',
        lastLightCheckAt: 3000,
        lastSuccessfulScanAt: 4000,
        lastFullScanAt: 3500,
        lastScanId: 'scan-1',
        resumeCheckpoint: 'old-checkpoint',
      );
      await database.sourceScanDao.saveScanState(
        sourceId: 'source-1',
        lastLightCheckAt: 5000,
        lastSuccessfulScanAt: null,
        lastFullScanAt: null,
        lastScanId: null,
        resumeCheckpoint: null,
      );
      final state = await database.sourceScanDao.getStateForSource(
        'source-1',
      );
      expect(state, isNotNull);
      expect(state!.lastLightCheckAt, 5000);
      expect(state.lastSuccessfulScanAt, isNull);
      expect(state.lastFullScanAt, isNull);
      expect(state.lastScanId, isNull);
      expect(state.resumeCheckpoint, isNull);
    },
  );

  test(
    'Full Scan with per-file errors updates coverage but preserves last successful timestamp',
    () async {
      await createScan(scanId: 'previous-scan', scanType: 'incremental');
      await database.sourceScanDao.markStarted(
        scanId: 'previous-scan',
        startedAt: 3000,
      );
      await database.sourceScanDao.finishNonFullScan(
        scanId: 'previous-scan',
        finishedAt: 4000,
      );

      await createScan(scanId: 'scan-1', scanType: 'full');
      await database.sourceScanDao.markStarted(
        scanId: 'scan-1',
        startedAt: 5000,
      );
      await database.sourceScanDao.updateProgress(
        scanId: 'scan-1',
        filesDiscovered: 2,
        filesNew: 0,
        filesChanged: 0,
        errorCount: 1,
        updatedAt: 5500,
      );

      expect(
        await database.sourceScanDao.finishSuccessfulFullScan(
          scanId: 'scan-1',
          coverageComplete: true,
          finishedAt: 6000,
        ),
        isTrue,
      );

      final scan = await database.sourceScanDao.getById('scan-1');
      final state = await database.sourceScanDao.getStateForSource(
        'source-1',
      );
      expect(scan!.status, 'completed');
      expect(scan.errorCount, 1);
      expect(state, isNotNull);
      expect(state!.lastSuccessfulScanAt, 4000);
      expect(state.lastFullScanAt, 6000);
      expect(state.lastScanId, 'scan-1');
    },
  );

  test(
    'error-free Full Scan updates both successful and full-scan timestamps',
    () async {
      await createScan(scanId: 'scan-1', scanType: 'full');
      await database.sourceScanDao.markStarted(
        scanId: 'scan-1',
        startedAt: 3000,
      );

      expect(
        await database.sourceScanDao.finishSuccessfulFullScan(
          scanId: 'scan-1',
          coverageComplete: true,
          finishedAt: 5000,
        ),
        isTrue,
      );

      final state = await database.sourceScanDao.getStateForSource(
        'source-1',
      );
      expect(state, isNotNull);
      expect(state!.lastSuccessfulScanAt, 5000);
      expect(state.lastFullScanAt, 5000);
      expect(state.lastScanId, 'scan-1');
    },
  );

  test(
    'complete Full coverage reconciles only locations observed in this run',
    () async {
      await createScan(scanId: 'scan-1', scanType: 'full');
      await database.sourceScanDao.markStarted(scanId: 'scan-1', startedAt: 3000);
      await seedAssociation(audioFileId: 'audio-seen', locationId: 'location-seen', uri: 'file:///music/seen.flac');
      await seedAssociation(audioFileId: 'audio-missing', locationId: 'location-missing', uri: 'file:///music/missing.flac');
      expect(
        await database.sourceAudioFilesDao.markDiscovered(
          scanId: 'scan-1', sourceId: 'source-1',
          normalizedUri: 'file:///music/seen.flac', observedAt: 4500,
        ),
        1,
      );
      expect(
        await database.sourceScanDao.finishSuccessfulFullScan(
          scanId: 'scan-1', coverageComplete: true, finishedAt: 5000,
        ),
        isTrue,
      );
      final rows = await database.customSelect("""
        SELECT audio_file_id, presence_status FROM source_audio_files
        WHERE source_id = 'source-1' ORDER BY audio_file_id
      """).get();
      final statuses = {
        for (final row in rows)
          row.read<String>('audio_file_id'): row.read<String>('presence_status'),
      };
      expect(statuses, {'audio-missing': 'not_seen', 'audio-seen': 'present'});
      final state = await database.sourceScanDao.getStateForSource('source-1');
      expect(state!.lastFullScanAt, 5000);
    },
  );

  test('incomplete Full coverage cannot reconcile or advance scan state', () async {
    await createScan(scanId: 'scan-1', scanType: 'full');
    await database.sourceScanDao.markStarted(scanId: 'scan-1', startedAt: 3000);
    await seedAssociation(audioFileId: 'audio-missing', locationId: 'location-missing', uri: 'file:///music/missing.flac');
    expect(
      await database.sourceScanDao.finishSuccessfulFullScan(
        scanId: 'scan-1', coverageComplete: false, finishedAt: 5000,
      ),
      isFalse,
    );
    final association = await database.sourceAudioFilesDao.getForSource('source-1');
    final scan = await database.sourceScanDao.getById('scan-1');
    expect(association.single.presenceStatus, 'present');
    expect(scan!.status, 'running');
    expect(await database.sourceScanDao.getStateForSource('source-1'), isNull);
  });

  test('Full finalization refuses a disabled Source without reconciling', () async {
    await createScan(scanId: 'scan-1', scanType: 'full');
    await database.sourceScanDao.markStarted(scanId: 'scan-1', startedAt: 3000);
    await seedAssociation(audioFileId: 'audio-existing', locationId: 'location-existing', uri: 'file:///music/existing.flac');
    await database.musicSourcesDao.setEnabled(sourceId: 'source-1', enabled: false);
    expect(
      await database.sourceScanDao.finishSuccessfulFullScan(
        scanId: 'scan-1', coverageComplete: true, finishedAt: 5000,
      ),
      isFalse,
    );
    final association = await database.sourceAudioFilesDao.getForSource('source-1');
    final scan = await database.sourceScanDao.getById('scan-1');
    expect(association.single.presenceStatus, 'present');
    expect(scan!.status, 'running');
    expect(await database.sourceScanDao.getStateForSource('source-1'), isNull);
  });

  test('non-Full finalization refuses a disabled Source', () async {
    await createScan(scanId: 'scan-1', scanType: 'incremental');
    await database.sourceScanDao.markStarted(scanId: 'scan-1', startedAt: 3000);
    await database.musicSourcesDao.setEnabled(sourceId: 'source-1', enabled: false);
    expect(
      await database.sourceScanDao.finishNonFullScan(scanId: 'scan-1', finishedAt: 5000),
      isFalse,
    );
    final scan = await database.sourceScanDao.getById('scan-1');
    expect(scan!.status, 'running');
    expect(await database.sourceScanDao.getStateForSource('source-1'), isNull);
  });

  test('does not update a scan that does not exist', () async {
    final updated = await database.sourceScanDao.pauseScan(
      scanId: 'missing-scan',
      updatedAt: 5000,
    );

    expect(updated, 0);
  });

  test('recovers only running scans and preserves their progress', () async {
    await createScan(scanId: 'running', createdAt: 2000);
    await createScan(scanId: 'queued', createdAt: 2100);
    await createScan(scanId: 'paused', createdAt: 2200);
    await createScan(
      scanId: 'completed',
      scanType: 'incremental',
      createdAt: 2300,
    );

    await database.sourceScanDao.markStarted(
      scanId: 'running',
      startedAt: 2500,
    );
    await database.sourceScanDao.updateProgress(
      scanId: 'running',
      filesDiscovered: 0,
      filesNew: 15,
      filesChanged: 8,
      errorCount: 2,
      updatedAt: 2600,
    );
    // Current-version ScanRuns retain a ledger row for every counted URI.
    for (var index = 0; index < 120; index++) {
      await database.sourceScanDao.recordDiscoveredLocation(
        scanId: 'running',
        normalizedUri: 'file:///music/$index.flac',
        discoveredAt: 2700 + index,
      );
    }
    await database.sourceScanDao.markStarted(scanId: 'paused', startedAt: 2500);
    await database.sourceScanDao.pauseScan(scanId: 'paused', updatedAt: 2700);
    await database.sourceScanDao.markStarted(
      scanId: 'completed',
      startedAt: 2500,
    );
    await database.sourceScanDao.finishScan(
      scanId: 'completed',
      status: 'completed',
      finishedAt: 2800,
    );

    final recovered = await database.sourceScanDao.recoverInterruptedRuns(
      updatedAt: 5000,
    );

    expect(recovered, 1);

    final running = await database.sourceScanDao.getById('running');
    expect(running!.status, 'paused');
    expect(running.startedAt, 2500);
    expect(running.updatedAt, 5000);
    expect(running.finishedAt, isNull);
    expect(running.filesDiscovered, 120);
    expect(running.filesNew, 15);
    expect(running.filesChanged, 8);
    expect(running.errorCount, 2);

    final queued = await database.sourceScanDao.getById('queued');
    expect(queued!.status, 'queued');
    expect(queued.updatedAt, 2100);

    final paused = await database.sourceScanDao.getById('paused');
    expect(paused!.status, 'paused');
    expect(paused.updatedAt, 2700);

    final completed = await database.sourceScanDao.getById('completed');
    expect(completed!.status, 'completed');
    expect(completed.finishedAt, 2800);
    expect(completed.updatedAt, 2800);
  });

  test('returns zero when no running scans need recovery', () async {
    await createScan(scanId: 'queued');

    final recovered = await database.sourceScanDao.recoverInterruptedRuns(
      updatedAt: 5000,
    );

    expect(recovered, 0);
    final queued = await database.sourceScanDao.getById('queued');
    expect(queued!.status, 'queued');
    expect(queued.updatedAt, 2000);
  });
}
