import 'package:drift/drift.dart';

import '../database.dart';

class SourceScanDao extends DatabaseAccessor<AppDatabase> {
  SourceScanDao(super.attachedDatabase);

  Future<int> createScanRun({
    required String scanId,
    required String sourceId,
    required String scanType,
    required int createdAt,
  }) {
    return attachedDatabase
        .into(attachedDatabase.sourceScanRuns)
        .insert(
          SourceScanRunsCompanion.insert(
            scanId: scanId,
            sourceId: sourceId,
            scanType: scanType,
            status: 'queued',
            updatedAt: createdAt,
          ),
        );
  }

  Future<SourceScanRun?> getById(String scanId) {
    return (attachedDatabase.select(
      attachedDatabase.sourceScanRuns,
    )..where((scan) => scan.scanId.equals(scanId))).getSingleOrNull();
  }

  Future<List<SourceScanRun>> getRunsForSource(String sourceId) {
    return (attachedDatabase.select(attachedDatabase.sourceScanRuns)
          ..where((scan) => scan.sourceId.equals(sourceId))
          ..orderBy([(scan) => OrderingTerm.desc(scan.updatedAt)]))
        .get();
  }

  /// Starts a scan only when it is queued.
  ///
  /// Returns 0 if the scan does not exist or is not queued.
  Future<int> markStarted({required String scanId, required int startedAt}) {
    return (attachedDatabase.update(attachedDatabase.sourceScanRuns)..where(
          (scan) => scan.scanId.equals(scanId) & scan.status.equals('queued'),
        ))
        .write(
          SourceScanRunsCompanion(
            status: const Value('running'),
            startedAt: Value(startedAt),
            updatedAt: Value(startedAt),
            finishedAt: const Value(null),
          ),
        );
  }

  /// Pauses a scan only when it is running.
  ///
  /// Returns 0 if the scan does not exist or is not running.
  Future<int> pauseScan({required String scanId, required int updatedAt}) {
    return (attachedDatabase.update(attachedDatabase.sourceScanRuns)..where(
          (scan) => scan.scanId.equals(scanId) & scan.status.equals('running'),
        ))
        .write(
          SourceScanRunsCompanion(
            status: const Value('paused'),
            updatedAt: Value(updatedAt),
          ),
        );
  }

  /// Resumes a scan only when it is paused.
  ///
  /// Returns 0 if the scan does not exist or is not paused.
  Future<int> resumeScan({required String scanId, required int updatedAt}) {
    return (attachedDatabase.update(attachedDatabase.sourceScanRuns)..where(
          (scan) => scan.scanId.equals(scanId) & scan.status.equals('paused'),
        ))
        .write(
          SourceScanRunsCompanion(
            status: const Value('running'),
            updatedAt: Value(updatedAt),
          ),
        );
  }

  /// Updates counters only for a scan whose persisted status is running.
  ///
  /// The status predicate is part of the UPDATE itself, so a concurrent pause
  /// or finish prevents a late progress write. Returns 0 for every other state
  /// or when the scan does not exist.
  Future<int> updateProgress({
    required String scanId,
    required int filesDiscovered,
    required int filesNew,
    required int filesChanged,
    required int errorCount,
    required int updatedAt,
  }) {
    return (attachedDatabase.update(attachedDatabase.sourceScanRuns)..where(
          (scan) => scan.scanId.equals(scanId) & scan.status.equals('running'),
        ))
        .write(
          SourceScanRunsCompanion(
            filesDiscovered: Value(filesDiscovered),
            filesNew: Value(filesNew),
            filesChanged: Value(filesChanged),
            errorCount: Value(errorCount),
            updatedAt: Value(updatedAt),
          ),
        );
  }

  /// Finishes a running or paused scan.
  ///
  /// Returns 0 if the scan does not exist or is not running/paused.
  Future<int> finishScan({
    required String scanId,
    required String status,
    required int finishedAt,
  }) {
    const allowedStatuses = {'completed', 'failed', 'cancelled'};

    if (!allowedStatuses.contains(status)) {
      throw ArgumentError.value(
        status,
        'status',
        'Expected completed, failed or cancelled.',
      );
    }

    return (attachedDatabase.update(attachedDatabase.sourceScanRuns)..where(
          (scan) =>
              scan.scanId.equals(scanId) &
              scan.status.isIn(['running', 'paused']),
        ))
        .write(
          SourceScanRunsCompanion(
            status: Value(status),
            updatedAt: Value(finishedAt),
            finishedAt: Value(finishedAt),
          ),
        );
  }

  /// Atomically pauses all runs left in the running state after interruption.
  ///
  /// Queued, already paused and terminal runs are not modified.
  Future<int> recoverInterruptedRuns({required int updatedAt}) {
    return (attachedDatabase.update(attachedDatabase.sourceScanRuns)
          ..where((scan) => scan.status.equals('running')))
        .write(
          SourceScanRunsCompanion(
            status: const Value('paused'),
            updatedAt: Value(updatedAt),
          ),
        );
  }

  Future<SourceScanStateData?> getStateForSource(String sourceId) {
    return (attachedDatabase.select(
      attachedDatabase.sourceScanState,
    )..where((state) => state.sourceId.equals(sourceId))).getSingleOrNull();
  }

  /// Persists a complete snapshot. Nullable values are written as SQL NULL
  /// when null, clearing any previously stored value.
  Future<int> saveScanState({
    required String sourceId,
    required int? lastLightCheckAt,
    required int? lastSuccessfulScanAt,
    required int? lastFullScanAt,
    required String? lastScanId,
    required String? resumeCheckpoint,
  }) {
    return attachedDatabase
        .into(attachedDatabase.sourceScanState)
        .insertOnConflictUpdate(
          SourceScanStateCompanion.insert(
            sourceId: sourceId,
            lastLightCheckAt: Value(lastLightCheckAt),
            lastSuccessfulScanAt: Value(lastSuccessfulScanAt),
            lastFullScanAt: Value(lastFullScanAt),
            lastScanId: Value(lastScanId),
            resumeCheckpoint: Value(resumeCheckpoint),
          ),
        );
  }
}
