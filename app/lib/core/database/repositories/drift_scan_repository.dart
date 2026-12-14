import '../contracts/scan_repository.dart';
import '../daos/source_scan_dao.dart';
import '../database.dart';
import '../models/scan_run_record.dart';
import '../models/source_scan_state_record.dart';

class DriftScanRepository implements ScanRepository {
  DriftScanRepository(this._sourceScanDao);

  final SourceScanDao _sourceScanDao;

  @override
  Future<void> createScanRun({
    required String scanId,
    required String sourceId,
    required ScanType scanType,
    required int createdAt,
  }) async {
    await _sourceScanDao.createScanRun(
      scanId: scanId,
      sourceId: sourceId,
      scanType: _scanTypeToString(scanType),
      createdAt: createdAt,
    );
  }

  @override
  Future<ScanRunRecord?> getById(String scanId) async {
    final scan = await _sourceScanDao.getById(scanId);
    return scan == null ? null : _toScanRunRecord(scan);
  }

  @override
  Future<List<ScanRunRecord>> getRunsForSource(String sourceId) async {
    final scans = await _sourceScanDao.getRunsForSource(sourceId);

    return scans.map(_toScanRunRecord).toList(growable: false);
  }

  @override
  Future<int> countDistinctTracksForScan(String scanId) =>
      _sourceScanDao.countDistinctTracksForScan(scanId);

  @override
  Future<bool> markStarted({
    required String scanId,
    required int startedAt,
  }) async {
    final updatedRows = await _sourceScanDao.markStarted(
      scanId: scanId,
      startedAt: startedAt,
    );

    return updatedRows > 0;
  }

  @override
  Future<bool> pauseScan({
    required String scanId,
    required int updatedAt,
  }) async {
    final updatedRows = await _sourceScanDao.pauseScan(
      scanId: scanId,
      updatedAt: updatedAt,
    );

    return updatedRows > 0;
  }

  @override
  Future<bool> resumeScan({
    required String scanId,
    required int updatedAt,
  }) async {
    final updatedRows = await _sourceScanDao.resumeScan(
      scanId: scanId,
      updatedAt: updatedAt,
    );

    return updatedRows > 0;
  }

  @override
  Future<int?> recordDiscoveredLocation({
    required String scanId,
    required String normalizedUri,
    required int discoveredAt,
  }) {
    return _sourceScanDao.recordDiscoveredLocation(
      scanId: scanId,
      normalizedUri: normalizedUri,
      discoveredAt: discoveredAt,
    );
  }

  @override
  Future<bool> updateProgress({
    required String scanId,
    required int filesDiscovered,
    required int filesNew,
    required int filesChanged,
    required int errorCount,
    required int updatedAt,
  }) async {
    final updatedRows = await _sourceScanDao.updateProgress(
      scanId: scanId,
      filesDiscovered: filesDiscovered,
      filesNew: filesNew,
      filesChanged: filesChanged,
      errorCount: errorCount,
      updatedAt: updatedAt,
    );

    return updatedRows > 0;
  }

  @override
  Future<bool> finishScan({
    required String scanId,
    required ScanRunStatus status,
    required int finishedAt,
  }) async {
    if (!_isTerminalStatus(status)) {
      throw ArgumentError.value(
        status,
        'status',
        'Only completed, failed or cancelled statuses are terminal.',
      );
    }

    final updatedRows = await _sourceScanDao.finishScan(
      scanId: scanId,
      status: _scanRunStatusToString(status),
      finishedAt: finishedAt,
    );

    return updatedRows > 0;
  }

  @override
  Future<bool> finishNonFullScan({required String scanId, required int finishedAt}) =>
      _sourceScanDao.finishNonFullScan(scanId: scanId, finishedAt: finishedAt);

  @override
  Future<bool> finishSuccessfulFullScan({
    required String scanId,
    required bool coverageComplete,
    required int finishedAt,
  }) {
    return _sourceScanDao.finishSuccessfulFullScan(
      scanId: scanId,
      coverageComplete: coverageComplete,
      finishedAt: finishedAt,
    );
  }

  @override
  Future<int> recoverInterruptedRuns({required int updatedAt}) {
    return _sourceScanDao.recoverInterruptedRuns(updatedAt: updatedAt);
  }

  @override
  Future<SourceScanStateRecord?> getStateForSource(String sourceId) async {
    final state = await _sourceScanDao.getStateForSource(sourceId);

    if (state == null) {
      return null;
    }

    return SourceScanStateRecord(
      sourceId: state.sourceId,
      lastLightCheckAt: state.lastLightCheckAt,
      lastSuccessfulScanAt: state.lastSuccessfulScanAt,
      lastFullScanAt: state.lastFullScanAt,
      lastScanId: state.lastScanId,
      resumeCheckpoint: state.resumeCheckpoint,
    );
  }

  @override
  Future<void> saveScanState({
    required String sourceId,
    required int? lastLightCheckAt,
    required int? lastSuccessfulScanAt,
    required int? lastFullScanAt,
    required String? lastScanId,
    required String? resumeCheckpoint,
  }) async {
    await _sourceScanDao.saveScanState(
      sourceId: sourceId,
      lastLightCheckAt: lastLightCheckAt,
      lastSuccessfulScanAt: lastSuccessfulScanAt,
      lastFullScanAt: lastFullScanAt,
      lastScanId: lastScanId,
      resumeCheckpoint: resumeCheckpoint,
    );
  }

  ScanRunRecord _toScanRunRecord(SourceScanRun scan) {
    return ScanRunRecord(
      scanId: scan.scanId,
      sourceId: scan.sourceId,
      scanType: _scanTypeFromString(scan.scanType),
      status: _scanRunStatusFromString(scan.status),
      startedAt: scan.startedAt,
      updatedAt: scan.updatedAt,
      finishedAt: scan.finishedAt,
      filesDiscovered: scan.filesDiscovered,
      filesNew: scan.filesNew,
      filesChanged: scan.filesChanged,
      errorCount: scan.errorCount,
    );
  }

  String _scanTypeToString(ScanType type) {
    return switch (type) {
      ScanType.light => 'light',
      ScanType.incremental => 'incremental',
      ScanType.full => 'full',
    };
  }

  ScanType _scanTypeFromString(String type) {
    return switch (type) {
      'light' => ScanType.light,
      'incremental' => ScanType.incremental,
      'full' => ScanType.full,
      _ => throw StateError('Unknown scan type: $type'),
    };
  }

  String _scanRunStatusToString(ScanRunStatus status) {
    return switch (status) {
      ScanRunStatus.queued => 'queued',
      ScanRunStatus.running => 'running',
      ScanRunStatus.paused => 'paused',
      ScanRunStatus.completed => 'completed',
      ScanRunStatus.failed => 'failed',
      ScanRunStatus.cancelled => 'cancelled',
    };
  }

  ScanRunStatus _scanRunStatusFromString(String status) {
    return switch (status) {
      'queued' => ScanRunStatus.queued,
      'running' => ScanRunStatus.running,
      'paused' => ScanRunStatus.paused,
      'completed' => ScanRunStatus.completed,
      'failed' => ScanRunStatus.failed,
      'cancelled' => ScanRunStatus.cancelled,
      _ => throw StateError('Unknown scan run status: $status'),
    };
  }

  bool _isTerminalStatus(ScanRunStatus status) {
    return switch (status) {
      ScanRunStatus.completed ||
      ScanRunStatus.failed ||
      ScanRunStatus.cancelled => true,
      ScanRunStatus.queued ||
      ScanRunStatus.running ||
      ScanRunStatus.paused => false,
    };
  }
}
