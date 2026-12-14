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
  /// [startedAt] represents the start of the current enumeration attempt, not
  /// the first-ever attempt. Refreshing it prevents observations from an
  /// earlier partial attempt from making files appear present after resume.
  /// Returns 0 if the scan does not exist or is not paused.
  Future<int> resumeScan({required String scanId, required int updatedAt}) {
    return (attachedDatabase.update(attachedDatabase.sourceScanRuns)..where(
          (scan) => scan.scanId.equals(scanId) & scan.status.equals('paused'),
        ))
        .write(
          SourceScanRunsCompanion(
            status: const Value('running'),
            startedAt: Value(updatedAt),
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

  /// Finishes a running or paused non-full scan, or fails/cancels a Full Scan.
  ///
  /// A successful Full Scan must use [finishSuccessfulFullScan]. Returns 0
  /// if the scan does not exist, has an invalid state, or is a Full Scan being
  /// completed through this generic method.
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

    // A successful full scan must use finishSuccessfulFullScan so that
    // presence reconciliation and ScanRun completion share one transaction.
    return (attachedDatabase.update(attachedDatabase.sourceScanRuns)..where(
      (scan) =>
          scan.scanId.equals(scanId) &
          scan.status.isIn(['running', 'paused']) &
          (status == 'completed'
              ? scan.scanType.isNotIn(['full'])
              : const Constant(true)),
    )).write(
          SourceScanRunsCompanion(
            status: Value(status),
            updatedAt: Value(finishedAt),
            finishedAt: Value(finishedAt),
          ),
        );
  }

  /// Atomically completes a Light or Incremental Scan and updates successful
  /// Source state only when the run has no errors. Non-Full scans may complete
  /// with errors, but successful timestamps are not advanced in that case.
  /// Full Scan must use [finishSuccessfulFullScan].
  Future<bool> finishNonFullScan({
    required String scanId,
    required int finishedAt,
  }) {
    return attachedDatabase.transaction(() async {
      final scan = await (attachedDatabase.select(attachedDatabase.sourceScanRuns)
        ..where((item) => item.scanId.equals(scanId))).getSingleOrNull();
      if (scan == null ||
          !const {'light', 'incremental'}.contains(scan.scanType) ||
          scan.status != 'running') {
        return false;
      }

      final source = await (attachedDatabase.select(attachedDatabase.musicSources)
        ..where((item) => item.sourceId.equals(scan.sourceId) &
            item.deletedAt.isNull() & item.accessStatus.equals('available')))
        .getSingleOrNull();
      if (source == null) return false;

      final updated = await (attachedDatabase.update(attachedDatabase.sourceScanRuns)
        ..where((item) => item.scanId.equals(scanId) &
            item.sourceId.equals(scan.sourceId) &
            item.scanType.isIn(['light', 'incremental']) &
            item.status.equals('running')))
        .write(SourceScanRunsCompanion(
          status: const Value('completed'),
          updatedAt: Value(finishedAt),
          finishedAt: Value(finishedAt),
        ));
      if (updated != 1) return false;

      if (scan.errorCount == 0) {
        final previous = await getStateForSource(scan.sourceId);
        await saveScanState(
          sourceId: scan.sourceId,
          lastLightCheckAt: scan.scanType == 'light' ? finishedAt : previous?.lastLightCheckAt,
          lastSuccessfulScanAt: scan.scanType == 'incremental' ? finishedAt : previous?.lastSuccessfulScanAt,
          lastFullScanAt: previous?.lastFullScanAt,
          lastScanId: scanId,
          resumeCheckpoint: null,
        );
      }
      return true;
    });
  }

  /// Completes a Full Scan only when the caller confirms complete enumeration
  /// coverage, then reconciles missing associations in one transaction.
  /// Per-file errors do not invalidate coverage. A Full Scan cannot be
  /// completed through [finishScan].
  Future<bool> finishSuccessfulFullScan({
    required String scanId,
    required bool coverageComplete,
    required int finishedAt,
  }) {
    return attachedDatabase.transaction(() async {
      final scan = await (attachedDatabase.select(
        attachedDatabase.sourceScanRuns,
      )..where((item) => item.scanId.equals(scanId))).getSingleOrNull();

      if (scan == null ||
          scan.scanType != 'full' ||
          scan.status != 'running' ||
          scan.startedAt == null ||
          !coverageComplete) {
        return false;
      }

      final source = await (attachedDatabase.select(
        attachedDatabase.musicSources,
      )..where(
        (item) =>
            item.sourceId.equals(scan.sourceId) &
            item.deletedAt.isNull() &
            item.accessStatus.equals('available'),
      )).getSingleOrNull();

      if (source == null) {
        return false;
      }

      final updatedRuns = await (attachedDatabase.update(
        attachedDatabase.sourceScanRuns,
      )..where(
        (item) =>
            item.scanId.equals(scanId) &
            item.sourceId.equals(scan.sourceId) &
            item.scanType.equals('full') &
            item.status.equals('running'),
      )).write(
        SourceScanRunsCompanion(
          status: const Value('completed'),
          updatedAt: Value(finishedAt),
          finishedAt: Value(finishedAt),
        ),
      );

      if (updatedRuns != 1) {
        return false;
      }

      await attachedDatabase.customUpdate(
        'UPDATE source_audio_files '
        'SET presence_status = ? '
        'WHERE source_id = ? '
        'AND last_seen_at < ?',
        variables: [
          const Variable<String>('not_seen'),
          Variable<String>(scan.sourceId),
          Variable<int>(scan.startedAt!),
        ],
        updates: {attachedDatabase.sourceAudioFiles},
      );

      final previousState = await getStateForSource(scan.sourceId);
      await saveScanState(
        sourceId: scan.sourceId,
        lastLightCheckAt: previousState?.lastLightCheckAt,
        lastSuccessfulScanAt: finishedAt,
        lastFullScanAt: finishedAt,
        lastScanId: scanId,
        resumeCheckpoint: null,
      );

      return true;
    });
  }

  /// Atomically pauses all runs left in the running state after interruption.
  ///
  /// Queued, already paused and terminal runs are not modified.
  Future<int> recoverInterruptedRuns({required int updatedAt}) {
    return (attachedDatabase.update(
      attachedDatabase.sourceScanRuns,
    )..where((scan) => scan.status.equals('running'))).write(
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
