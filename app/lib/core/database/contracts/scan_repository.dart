import '../models/scan_run_record.dart';
import '../models/source_scan_state_record.dart';

abstract interface class ScanRepository {
  Future<void> createScanRun({
    required String scanId,
    required String sourceId,
    required ScanType scanType,
    required int createdAt,
  });

  Future<ScanRunRecord?> getById(String scanId);

  Future<List<ScanRunRecord>> getRunsForSource(String sourceId);

  Future<bool> markStarted({required String scanId, required int startedAt});

  Future<bool> pauseScan({required String scanId, required int updatedAt});

  Future<bool> resumeScan({required String scanId, required int updatedAt});

  Future<bool> updateProgress({
    required String scanId,
    required int filesDiscovered,
    required int filesNew,
    required int filesChanged,
    required int errorCount,
    required int updatedAt,
  });

  Future<bool> finishScan({
    required String scanId,
    required ScanRunStatus status,
    required int finishedAt,
  });

  Future<SourceScanStateRecord?> getStateForSource(String sourceId);

  Future<void> saveScanState({
    required String sourceId,
    required int? lastLightCheckAt,
    required int? lastSuccessfulScanAt,
    required int? lastFullScanAt,
    required String? lastScanId,
    required String? resumeCheckpoint,
  });
}
