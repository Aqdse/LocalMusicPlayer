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
    expect(scan.startedAt, 3000);
    expect(scan.updatedAt, 5000);
  });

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

  test('updates scan progress counters', () async {
    await createScan();
    await database.sourceScanDao.markStarted(
      scanId: 'scan-1',
      startedAt: 3000,
    );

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

  test('finishes a running scan run', () async {
    await createScan();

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

  test('updates existing scan state', () async {
    await createScan();

    await database.sourceScanDao.saveScanState(
      sourceId: 'source-1',
      lastLightCheckAt: 3000,
      lastSuccessfulScanAt: null,
      lastFullScanAt: null,
      lastScanId: 'scan-1',
      resumeCheckpoint: 'old-checkpoint',
    );

    await database.sourceScanDao.saveScanState(
      sourceId: 'source-1',
      lastLightCheckAt: 5000,
      lastSuccessfulScanAt: 4500,
      lastFullScanAt: null,
      lastScanId: 'scan-1',
      resumeCheckpoint: 'new-checkpoint',
    );

    final state = await database.sourceScanDao.getStateForSource('source-1');

    expect(state, isNotNull);
    expect(state!.lastLightCheckAt, 5000);
    expect(state.lastSuccessfulScanAt, 4500);
    expect(state.lastFullScanAt, isNull);
    expect(state.lastScanId, 'scan-1');
    expect(state.resumeCheckpoint, 'new-checkpoint');
  });

  test('does not update a scan that does not exist', () async {
    final updated = await database.sourceScanDao.pauseScan(
      scanId: 'missing-scan',
      updatedAt: 5000,
    );

    expect(updated, 0);
  });
}
