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

  /// Counts distinct, resolved Track IDs on Source associations successfully
  /// processed during [scanId]. This is a per-run count, not the total library
  /// size: skipped associations and files without a resolved Track ID do not
  /// count. COUNT(DISTINCT) counts multiple physical files for one Track once
  /// and keeps memory usage independent of library size.
  Future<int> countDistinctTracksForScan(String scanId) async {
    final row = await attachedDatabase.customSelect(
      '''
      SELECT COUNT(DISTINCT audio_files.track_id) AS track_count
      FROM source_audio_files
      INNER JOIN audio_files
        ON audio_files.audio_file_id = source_audio_files.audio_file_id
      WHERE source_audio_files.last_scan_id = ?
        AND audio_files.track_id IS NOT NULL
      ''',
      variables: [Variable<String>(scanId)],
    ).getSingle();
    return row.read<int>('track_count');
  }

  /// Starts a scan only when it is queued.
  ///
  /// Returns 0 if the scan does not exist or is not queued.
  Future<int> markStarted({required String scanId, required int startedAt}) {
    return attachedDatabase.transaction(() async {
      final updated = await (attachedDatabase.update(
        attachedDatabase.sourceScanRuns,
      )..where(
        (scan) => scan.scanId.equals(scanId) & scan.status.equals('queued'),
      )).write(
        SourceScanRunsCompanion(
          status: const Value('running'),
          startedAt: Value(startedAt),
          updatedAt: Value(startedAt),
          finishedAt: const Value(null),
        ),
      );
      if (updated == 1) await _clearEnumerationObservations(scanId);
      return updated;
    });
  }

  /// Pauses a scan only when it is running.
  ///
  /// Returns 0 if the scan does not exist or is not running.
  Future<int> pauseScan({required String scanId, required int updatedAt}) {
    return attachedDatabase.transaction(() async {
      final updated = await (attachedDatabase.update(
        attachedDatabase.sourceScanRuns,
      )..where(
        (scan) => scan.scanId.equals(scanId) & scan.status.equals('running'),
      )).write(
        SourceScanRunsCompanion(
          status: const Value('paused'),
          updatedAt: Value(updatedAt),
        ),
      );
      if (updated == 1) await _clearEnumerationObservations(scanId);
      return updated;
    });
  }

  /// Resumes a scan only when it is paused.
  ///
  /// Starts a fresh physical-enumeration attempt for the resumed ScanRun.
  /// Its observation set is reset independently from timestamps and processing
  /// checkpoints. Returns 0 unless the run was paused.
  Future<int> resumeScan({required String scanId, required int updatedAt}) {
    return attachedDatabase.transaction(() async {
      await _ensureDiscoveredLocationsTable();
      await _resetLegacyDiscoveryCounter(scanId);
      final updated = await (attachedDatabase.update(
        attachedDatabase.sourceScanRuns,
      )..where(
        (scan) => scan.scanId.equals(scanId) & scan.status.equals('paused'),
      )).write(
        SourceScanRunsCompanion(
          status: const Value('running'),
          startedAt: Value(updatedAt),
          updatedAt: Value(updatedAt),
        ),
      );
      if (updated == 1) await _clearEnumerationObservations(scanId);
      return updated;
    });
  }

  /// Records a supported audio location once per ScanRun and atomically
  /// increments files_discovered for the first observation only.
  ///
  /// The durable ledger survives pause, resume and process recovery. It is
  /// deliberately separate from the TEMP enumeration-observation set used
  /// exclusively by Full Scan reconciliation. Returns the persisted counter,
  /// or null when the ScanRun is not running.
  Future<int?> recordDiscoveredLocation({
    required String scanId,
    required String normalizedUri,
    required int discoveredAt,
  }) {
    if (normalizedUri.trim().isEmpty) {
      throw ArgumentError.value(normalizedUri, 'normalizedUri');
    }

    return attachedDatabase.transaction(() async {
      await _ensureDiscoveredLocationsTable();
      final scan = await (attachedDatabase.select(
        attachedDatabase.sourceScanRuns,
      )..where((item) => item.scanId.equals(scanId) & item.status.equals('running')))
          .getSingleOrNull();
      if (scan == null) return null;

      final inserted = await attachedDatabase.customUpdate(
        'INSERT OR IGNORE INTO source_scan_discovered_locations '
        '(scan_id, normalized_uri, discovered_at) VALUES (?, ?, ?)',
        variables: [
          Variable<String>(scanId),
          Variable<String>(normalizedUri),
          Variable<int>(discoveredAt),
        ],
      );

      if (inserted == 1) {
        final updated = await attachedDatabase.customUpdate(
          'UPDATE source_scan_runs '
          'SET files_discovered = files_discovered + 1, updated_at = ? '
          'WHERE scan_id = ? AND status = \'running\'',
          variables: [
            Variable<int>(discoveredAt),
            Variable<String>(scanId),
          ],
        );
        if (updated != 1) {
          throw StateError('Discovered location could not update its running ScanRun.');
        }
      }

      final latest = await getById(scanId);
      return latest?.filesDiscovered;
    });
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
    return attachedDatabase.transaction(() async {
      final updated = await (attachedDatabase.update(
        attachedDatabase.sourceScanRuns,
      )..where(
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
      if (updated == 1) {
        await _clearEnumerationObservations(scanId);
        await _clearDiscoveredLocations(scanId);
      }
      return updated;
    });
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
            item.deletedAt.isNull() &
            item.isEnabled.equals(1) &
            item.accessStatus.equals('available')))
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
      await _clearEnumerationObservations(scanId);
      await _clearDiscoveredLocations(scanId);
      return true;
    });
  }

  /// Completes a Full Scan only when the caller confirms complete enumeration
  /// coverage, then reconciles missing associations in one transaction.
  /// Per-file errors do not invalidate coverage. Full coverage always
  /// advances lastFullScanAt; lastSuccessfulScanAt advances only when the
  /// run has no errors. A Full Scan cannot be completed through [finishScan].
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
            item.isEnabled.equals(1) &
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

      await _ensureEnumerationObservationsTable();
      await attachedDatabase.customUpdate(
        '''
        UPDATE source_audio_files AS saf
        SET presence_status = 'not_seen'
        WHERE saf.source_id = ?
          AND NOT EXISTS (
            SELECT 1
            FROM audio_file_locations AS afl
            INNER JOIN temp.source_scan_seen_locations AS seen
              ON seen.source_id = saf.source_id
              AND seen.scan_id = ?
              AND seen.normalized_uri = afl.normalized_uri
            WHERE afl.location_id = saf.location_id
              AND afl.audio_file_id = saf.audio_file_id
              AND afl.is_current = 1
          )
        ''',
        variables: [
          Variable<String>(scan.sourceId),
          Variable<String>(scanId),
        ],
        updates: {attachedDatabase.sourceAudioFiles},
      );

      final previousState = await getStateForSource(scan.sourceId);
      await saveScanState(
        sourceId: scan.sourceId,
        lastLightCheckAt: previousState?.lastLightCheckAt,
        lastSuccessfulScanAt: scan.errorCount == 0
            ? finishedAt
            : previousState?.lastSuccessfulScanAt,
        lastFullScanAt: finishedAt,
        lastScanId: scanId,
        resumeCheckpoint: null,
      );
      await _clearEnumerationObservations(scanId);
      await _clearDiscoveredLocations(scanId);

      return true;
    });
  }

  /// Atomically pauses all runs left in the running state after interruption.
  ///
  /// Queued and terminal runs are not modified. Legacy paused/running runs
  /// without a durable discovery ledger have files_discovered reset to zero;
  /// their next full re-enumeration rebuilds the unique count.
  Future<int> recoverInterruptedRuns({required int updatedAt}) {
    return attachedDatabase.transaction(() async {
      await _ensureDiscoveredLocationsTable();
      final updated = await (attachedDatabase.update(
        attachedDatabase.sourceScanRuns,
      )..where((scan) => scan.status.equals('running'))).write(
        SourceScanRunsCompanion(
          status: const Value('paused'),
          updatedAt: Value(updatedAt),
        ),
      );
      await _ensureEnumerationObservationsTable();
      await attachedDatabase.customStatement(
        "DELETE FROM temp.source_scan_seen_locations "
        "WHERE scan_id IN (SELECT scan_id FROM source_scan_runs WHERE status = 'paused')",
      );
      // Older app versions persisted this counter without a discovery ledger.
      // Those runs will be fully re-enumerated on Resume, so restart their
      // unique count from zero while preserving counters for ledger-backed runs.
      await attachedDatabase.customStatement('''
        UPDATE source_scan_runs
        SET files_discovered = 0
        WHERE status = 'paused'
          AND files_discovered > 0
          AND NOT EXISTS (
            SELECT 1 FROM source_scan_discovered_locations AS discovered
            WHERE discovered.scan_id = source_scan_runs.scan_id
          )
      ''');
      return updated;
    });
  }

  Future<SourceScanStateData?> getStateForSource(String sourceId) {
    return (attachedDatabase.select(
      attachedDatabase.sourceScanState,
    )..where((state) => state.sourceId.equals(sourceId))).getSingleOrNull();
  }

  Future<void> _resetLegacyDiscoveryCounter(String scanId) async {
    final scan = await getById(scanId);
    if (scan == null || scan.filesDiscovered == 0) return;

    final ledgerCount = await attachedDatabase.customSelect(
      'SELECT COUNT(*) AS count FROM source_scan_discovered_locations '
      'WHERE scan_id = ?',
      variables: [Variable<String>(scanId)],
    ).getSingle().then((row) => row.read<int>('count'));
    if (ledgerCount == 0) {
      await attachedDatabase.customUpdate(
        'UPDATE source_scan_runs SET files_discovered = 0 '
        'WHERE scan_id = ? AND status = \'paused\'',
        variables: [Variable<String>(scanId)],
      );
    }
  }

  Future<void> _ensureDiscoveredLocationsTable() {
    return attachedDatabase.customStatement('''
      CREATE TABLE IF NOT EXISTS source_scan_discovered_locations (
        scan_id TEXT NOT NULL,
        normalized_uri TEXT NOT NULL CHECK (length(trim(normalized_uri)) > 0),
        discovered_at INTEGER NOT NULL,
        PRIMARY KEY (scan_id, normalized_uri),
        FOREIGN KEY (scan_id)
          REFERENCES source_scan_runs(scan_id) ON DELETE CASCADE
      ) WITHOUT ROWID
    ''');
  }

  Future<void> _clearDiscoveredLocations(String scanId) async {
    await _ensureDiscoveredLocationsTable();
    await attachedDatabase.customUpdate(
      'DELETE FROM source_scan_discovered_locations WHERE scan_id = ?',
      variables: [Variable<String>(scanId)],
    );
  }

  Future<void> _ensureEnumerationObservationsTable() {
    return attachedDatabase.customStatement('''
      CREATE TEMP TABLE IF NOT EXISTS source_scan_seen_locations (
        scan_id TEXT NOT NULL,
        source_id TEXT NOT NULL,
        normalized_uri TEXT NOT NULL,
        PRIMARY KEY (scan_id, source_id, normalized_uri)
      ) WITHOUT ROWID
    ''');
  }

  Future<void> _clearEnumerationObservations(String scanId) async {
    await _ensureEnumerationObservationsTable();
    // customStatement passes raw values to sqlite3, not Drift Variables.
    // Escape the identifier before embedding it in this fixed SQL statement.
    final escapedScanId = scanId.replaceAll("'", "''");
    await attachedDatabase.customStatement(
      "DELETE FROM temp.source_scan_seen_locations WHERE scan_id = '$escapedScanId'",
    );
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
