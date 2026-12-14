import 'package:drift/drift.dart';

import 'database.dart';

/// Additive Scanner persistence extension for the existing Schema v5 database.
///
/// Kept outside the v6 candidate schema: the extension uses its own tables and
/// does not consume or change SQLite user_version.
Future<void> ensureScannerEnumerationSchema(AppDatabase database) async {
  await database.transaction(() async {
    await database.customStatement('''
      CREATE TABLE IF NOT EXISTS source_scan_enumeration_attempts (
        attempt_id INTEGER PRIMARY KEY AUTOINCREMENT,
        scan_id TEXT NOT NULL,
        source_id TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        is_current INTEGER NOT NULL DEFAULT 1
          CHECK (is_current IN (0, 1)),
        FOREIGN KEY (scan_id, source_id)
          REFERENCES source_scan_runs(scan_id, source_id)
          ON DELETE CASCADE
      )
    ''');
    await database.customStatement('''
      CREATE UNIQUE INDEX IF NOT EXISTS
        source_scan_enumeration_attempts_current_uq
      ON source_scan_enumeration_attempts(scan_id)
      WHERE is_current = 1
    ''');
    await database.customStatement('''
      CREATE TABLE IF NOT EXISTS source_scan_enumeration_observations (
        attempt_id INTEGER NOT NULL,
        source_id TEXT NOT NULL,
        location_id TEXT NOT NULL,
        PRIMARY KEY (attempt_id, source_id, location_id),
        FOREIGN KEY (attempt_id)
          REFERENCES source_scan_enumeration_attempts(attempt_id)
          ON DELETE CASCADE,
        FOREIGN KEY (source_id, location_id)
          REFERENCES source_audio_files(source_id, location_id)
          ON DELETE CASCADE
      )
    ''');
    await database.customStatement('''
      CREATE INDEX IF NOT EXISTS
        source_scan_enumeration_observations_location_idx
      ON source_scan_enumeration_observations(source_id, location_id)
    ''');
  });
}

/// Owns the current Full Scan enumeration attempt and its observed associations.
class ScannerEnumerationDao extends DatabaseAccessor<AppDatabase> {
  ScannerEnumerationDao(super.attachedDatabase);

  Future<void> beginAttempt({
    required String scanId,
    required String sourceId,
    required int createdAt,
  }) async {
    await attachedDatabase.customUpdate(
      '''
      UPDATE source_scan_enumeration_attempts
      SET is_current = 0
      WHERE scan_id = ? AND is_current = 1
      ''',
      variables: [Variable<String>(scanId)],
    );
    await attachedDatabase.customInsert(
      '''
      INSERT INTO source_scan_enumeration_attempts
        (scan_id, source_id, created_at, is_current)
      SELECT scan_id, source_id, ?, 1
      FROM source_scan_runs
      WHERE scan_id = ? AND source_id = ?
        AND scan_type = 'full' AND status = 'running'
      ''',
      variables: [
        Variable<int>(createdAt),
        Variable<String>(scanId),
        Variable<String>(sourceId),
      ],
    );
  }

  Future<void> endAttempt(String scanId) async {
    await attachedDatabase.customUpdate(
      '''
      UPDATE source_scan_enumeration_attempts
      SET is_current = 0
      WHERE scan_id = ? AND is_current = 1
      ''',
      variables: [Variable<String>(scanId)],
    );
  }

  Future<int?> currentAttemptId(String scanId) async {
    final row = await attachedDatabase.customSelect(
      '''
      SELECT attempt_id
      FROM source_scan_enumeration_attempts
      WHERE scan_id = ? AND is_current = 1
      LIMIT 1
      ''',
      variables: [Variable<String>(scanId)],
    ).getSingleOrNull();
    return row?.read<int>('attempt_id');
  }

  Future<bool> recordObservation({
    required String scanId,
    required String sourceId,
    required String locationId,
  }) async {
    final inserted = await attachedDatabase.customUpdate(
      '''
      INSERT OR IGNORE INTO source_scan_enumeration_observations
        (attempt_id, source_id, location_id)
      SELECT attempt.attempt_id, ?, ?
      FROM source_scan_enumeration_attempts AS attempt
      INNER JOIN source_scan_runs AS scan
        ON scan.scan_id = attempt.scan_id
       AND scan.source_id = attempt.source_id
      INNER JOIN source_audio_files AS association
        ON association.source_id = ?
       AND association.location_id = ?
      WHERE attempt.scan_id = ?
        AND attempt.source_id = ?
        AND attempt.is_current = 1
        AND scan.status = 'running'
      ''',
      variables: [
        Variable<String>(sourceId),
        Variable<String>(locationId),
        Variable<String>(sourceId),
        Variable<String>(locationId),
        Variable<String>(scanId),
        Variable<String>(sourceId),
      ],
    );
    return inserted > 0;
  }

  Future<int> reconcile({
    required String scanId,
    required String sourceId,
  }) async {
    final attemptId = await currentAttemptId(scanId);
    if (attemptId == null) return 0;
    return attachedDatabase.customUpdate(
      '''
      UPDATE source_audio_files
      SET presence_status = 'not_seen'
      WHERE source_id = ?
        AND NOT EXISTS (
          SELECT 1
          FROM source_scan_enumeration_observations AS observation
          WHERE observation.attempt_id = ?
            AND observation.source_id = source_audio_files.source_id
            AND observation.location_id = source_audio_files.location_id
        )
      ''',
      variables: [
        Variable<String>(sourceId),
        Variable<int>(attemptId),
      ],
    );
  }
}
