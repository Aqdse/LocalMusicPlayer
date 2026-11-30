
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
    return attachedDatabase.into(attachedDatabase.sourceScanRuns).insert(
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
    return (attachedDatabase.select(attachedDatabase.sourceScanRuns)
          ..where((scan) => scan.scanId.equals(scanId)))
        .getSingleOrNull();
  }

  Future<List<SourceScanRun>> getRunsForSource(String sourceId) {
    return (attachedDatabase.select(attachedDatabase.sourceScanRuns)
          ..where((scan) => scan.sourceId.equals(sourceId))
          ..orderBy([
            (scan) => OrderingTerm.desc(scan.updatedAt),
          ]))
        .get();
  }

  Future<int> markStarted({
    required String scanId,
    required int startedAt,
  }) {
    return (attachedDatabase.update(attachedDatabase.sourceScanRuns)
          ..where((scan) => scan.scanId.equals(scanId)))
        .write(
      SourceScanRunsCompanion(
        status: const Value('running'),
        startedAt: Value(startedAt),
        updatedAt: Value(startedAt),
        finishedAt: const Value(null),
      ),
    );
  }

  Future<int> pauseScan({
    required String scanId,
    required int updatedAt,
  }) {
    return (attachedDatabase.update(attachedDatabase.sourceScanRuns)
          ..where((scan) => scan.scanId.equals(scanId)))
        .write(
      SourceScanRunsCompanion(
        status: const Value('paused'),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<int> resumeScan({
    required String scanId,
    required int updatedAt,
  }) {
    return (attachedDatabase.update(attachedDatabase.sourceScanRuns)
          ..where((scan) => scan.scanId.equals(scanId)))
        .write(
      SourceScanRunsCompanion(
        status: const Value('running'),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<int> updateProgress({
    required String scanId,
    required int filesDiscovered,
    required int filesNew,
    required int filesChanged,
    required int errorCount,
    required int updatedAt,
  }) {
    return (attachedDatabase.update(attachedDatabase.sourceScanRuns)
          ..where((scan) => scan.scanId.equals(scanId)))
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

  Future<int> finishScan({
    required String scanId,
    required String status,
    required int finishedAt,
  }) {
    const allowedStatuses = {
      'completed',
      'failed',
      'cancelled',
    };

    if (!allowedStatuses.contains(status)) {
      throw ArgumentError.value(
        status,
        'status',
        'Expected completed, failed or cancelled.',
      );
    }

    return (attachedDatabase.update(attachedDatabase.sourceScanRuns)
          ..where((scan) => scan.scanId.equals(scanId)))
        .write(
      SourceScanRunsCompanion(
        status: Value(status),
        updatedAt: Value(finishedAt),
        finishedAt: Value(finishedAt),
      ),
    );
  }

  Future<SourceScanStateData?> getStateForSource(String sourceId) {
    return (attachedDatabase.select(attachedDatabase.sourceScanState)
          ..where((state) => state.sourceId.equals(sourceId)))
        .getSingleOrNull();
  }

  Future<int> saveScanState({
    required String sourceId,
    int? lastLightCheckAt,
    int? lastSuccessfulScanAt,
    int? lastFullScanAt,
    String? lastScanId,
    String? resumeCheckpoint,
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
