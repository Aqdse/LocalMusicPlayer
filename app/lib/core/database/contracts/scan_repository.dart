import '../models/scan_run_record.dart';
import '../models/source_scan_state_record.dart';

/// Public persistence contract for scan history and per-Source scan state.
///
/// Implementations must enforce scan-state transition rules atomically with
/// the corresponding database update.
abstract interface class ScanRepository {
  Future<void> createScanRun({
    required String scanId,
    required String sourceId,
    required ScanType scanType,
    required int createdAt,
  });

  Future<ScanRunRecord?> getById(String scanId);

  Future<List<ScanRunRecord>> getRunsForSource(String sourceId);

  /// Counts distinct logical Tracks successfully associated with files during
  /// this ScanRun. Files without a resolved Track ID are excluded.
  Future<int> countDistinctTracksForScan(String scanId);

  Future<bool> markStarted({required String scanId, required int startedAt});

  Future<bool> pauseScan({required String scanId, required int updatedAt});

  Future<bool> resumeScan({required String scanId, required int updatedAt});

  /// Counts a supported normalized location once for the lifetime of a
  /// ScanRun, including across pause, resume and process recovery.
  ///
  /// The location ledger insert and filesDiscovered increment are atomic.
  /// Returns the persisted unique-location count, or null unless the run is
  /// currently running. Processing success/checkpoints do not affect it.
  Future<int?> recordDiscoveredLocation({
    required String scanId,
    required String normalizedUri,
    required int discoveredAt,
  });

  /// Updates counters only while the scan run is in [ScanRunStatus.running].
  ///
  /// Returns false when the run does not exist or is not running. In that
  /// case no counters or timestamps are changed.
  Future<bool> updateProgress({
    required String scanId,
    required int filesDiscovered,
    required int filesNew,
    required int filesChanged,
    required int errorCount,
    required int updatedAt,
  });

  /// Finishes a non-full scan, or marks a Full Scan failed/cancelled.
  ///
  /// A Full Scan may only reach [ScanRunStatus.completed] through
  /// [finishSuccessfulFullScan], which also reconciles Source associations.
  Future<bool> finishScan({
    required String scanId,
    required ScanRunStatus status,
    required int finishedAt,
  });

  /// Atomically completes a running Light or Incremental Scan.
  ///
  /// Completion and successful Source scan-state persistence share one
  /// transaction. With zero errors, Light updates only lastLightCheckAt;
  /// Incremental updates only lastSuccessfulScanAt. Both preserve lastFullScanAt,
  /// set lastScanId and clear resumeCheckpoint. With errors, the ScanRun may
  /// complete but successful timestamps/state are not advanced.
  /// Returns false unless the run is running, non-Full, and its Source is
  /// active and available.
  Future<bool> finishNonFullScan({required String scanId, required int finishedAt});

  /// Atomically completes a Full Scan whose enumeration coverage is complete
  /// and marks unobserved Source associations as not seen.
  ///
  /// [coverageComplete] is true only after a normal terminal Storage event
  /// with complete coverage and no subtree enumeration errors. Per-file
  /// metadata, processing and registration errors do not invalidate coverage
  /// and may remain reflected in ScanRun.errorCount.
  ///
  /// Per-file errors do not invalidate complete physical coverage:
  /// lastFullScanAt advances after reconciliation, while
  /// lastSuccessfulScanAt advances only when errorCount is zero.
  ///
  /// Returns false unless [coverageComplete] is true, the Source is active and
  /// available, and the matching Full Scan is running. Completion,
  /// reconciliation and Source scan-state persistence share one transaction.
  Future<bool> finishSuccessfulFullScan({
    required String scanId,
    required bool coverageComplete,
    required int finishedAt,
  });

  /// Recovers every interrupted running scan by changing its status to paused.
  ///
  /// Queued and terminal runs are left unchanged. Scan IDs, counters other
  /// than a legacy discovery total, start timestamps and finish timestamps are
  /// preserved. A pre-ledger paused run with no discovery rows has
  /// filesDiscovered reset to zero because Resume re-enumerates the full Source
  /// and rebuilds the unique count. Returns the number of running runs changed.
  Future<int> recoverInterruptedRuns({required int updatedAt});

  Future<SourceScanStateRecord?> getStateForSource(String sourceId);

  /// Replaces the complete persisted state snapshot for [sourceId].
  ///
  /// Every argument is written on each call. A null value explicitly clears
  /// that nullable column; it never means leave the previous value unchanged.
  /// The row is inserted when no state exists, otherwise the existing row is
  /// fully replaced.
  Future<void> saveScanState({
    required String sourceId,
    required int? lastLightCheckAt,
    required int? lastSuccessfulScanAt,
    required int? lastFullScanAt,
    required String? lastScanId,
    required String? resumeCheckpoint,
  });
}
