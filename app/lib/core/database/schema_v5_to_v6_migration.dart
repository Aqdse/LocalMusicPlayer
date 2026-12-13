import 'dart:math';

import 'package:drift/drift.dart';

import 'schema_v6_database.dart';
import 'schema_v6_triggers.dart';

/// Migrates a populated v5 database to the v6 Track–AudioFile segment model.
///
/// The caller supplies the open v5 database and an unopened v6 database
/// instance. The v6 instance is used only as the source of generated table and
/// index definitions; all SQL is executed against [database].
///
/// The whole conversion, including PRAGMA user_version, is atomic. Foreign-key
/// enforcement is disabled before the transaction because SQLite does not
/// allow changing that pragma while a transaction is active. It is restored
/// even when migration fails.
Future<void> migrateV5DatabaseToV6({
  required GeneratedDatabase database,
  required SchemaV6Database target,
}) async {
  final oldVersion = await _pragmaInt(database, 'user_version');
  if (oldVersion != 5) {
    throw StateError('Expected SQLite user_version 5, got $oldVersion.');
  }

  final foreignKeysBefore = await _pragmaInt(database, 'foreign_keys');
  if (foreignKeysBefore != 1) {
    throw StateError(
      'Expected foreign_keys=1 before migration, got $foreignKeysBefore.',
    );
  }

  await database.customStatement('PRAGMA foreign_keys = OFF');

  try {
    await database.transaction(() async {
      final migrator = Migrator(database);

      // Creates only missing tables because Drift emits CREATE TABLE IF NOT
      // EXISTS. Existing v5 tables are rebuilt explicitly below.
      for (final entity in target.allSchemaEntities.whereType<TableInfo>()) {
        await migrator.createTable(entity);
      }

      await _dropObsoleteV5Objects(database);
      await _createLegacySegmentMap(database);

      await _assertAllLegacySegmentReferencesResolve(database);

      await _migrateTrackMetadata(migrator, target);
      await _migrateTrackArtists(migrator, target);
      await _migrateTrackAlbums(migrator, target);
      await _migratePlaybackState(migrator, target);
      await _migratePlaybackQueue(migrator, target);

      await _migrateAlbums(migrator, target);
      await _migrateAlbumArtists(migrator, target);
      await _migrateAudioFileLocations(migrator, target);
      await _migrateAudioFiles(migrator, target);

      await database.customStatement('''
        INSERT INTO track_segment_preferences (
          track_id, segment_id, selected_at
        )
        SELECT p.track_id, m.segment_id, p.selected_at
        FROM track_audio_file_preferences p
        JOIN _v5_segment_map m
          ON m.track_id = p.track_id
         AND m.audio_file_id = p.audio_file_id
      ''');

      await database.customStatement(
        'DROP TABLE track_audio_file_preferences',
      );

      // Some indexes are unchanged between v5 and v6 and survive because
      // their tables are not rebuilt. Drift's createIndex() does not use
      // IF NOT EXISTS, so create only target indexes that are actually absent.
      final existingIndexRows = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index'",
          )
          .get();
      final existingIndexNames = existingIndexRows
          .map((row) => row.read<String>('name'))
          .toSet();

      for (final entity in target.allSchemaEntities.whereType<Index>()) {
        if (existingIndexNames.contains(entity.entityName)) continue;
        await migrator.createIndex(entity);
      }

      for (final statement in schemaV6TriggerStatements) {
        await database.customStatement(statement);
      }

      await database.customStatement('DROP TABLE _v5_segment_map');

      await _validateV6Database(database);

      // user_version is changed before COMMIT so a failed conversion cannot
      // leave a v6 schema labelled as v5 (or vice versa).
      await database.customStatement('PRAGMA user_version = 6');
      final migratedVersion = await _pragmaInt(database, 'user_version');
      if (migratedVersion != 6) {
        throw StateError(
          'Migration did not set user_version to 6 (got $migratedVersion).',
        );
      }
    });
  } finally {
    await database.customStatement('PRAGMA foreign_keys = ON');
  }

  final finalForeignKeys = await _pragmaInt(database, 'foreign_keys');
  if (finalForeignKeys != 1) {
    throw StateError(
      'Migration did not restore foreign_keys=1 (got $finalForeignKeys).',
    );
  }

  final finalVersion = await _pragmaInt(database, 'user_version');
  if (finalVersion != 6) {
    throw StateError(
      'Migration committed without user_version 6 (got $finalVersion).',
    );
  }
}

Future<void> _dropObsoleteV5Objects(GeneratedDatabase database) async {
  await database.customStatement(
    'DROP TRIGGER IF EXISTS clear_playback_state_before_track_delete',
  );
  await database.customStatement(
    'DROP TRIGGER IF EXISTS clear_playback_audio_file_before_delete',
  );
  await database.customStatement('DROP INDEX IF EXISTS audio_files_track_idx');
  await database.customStatement(
    'DROP INDEX IF EXISTS playback_queue_items_audio_file_idx',
  );
}

Future<void> _createLegacySegmentMap(GeneratedDatabase database) async {
  await database.customStatement('''
    CREATE TEMP TABLE _v5_segment_map (
      track_id TEXT NOT NULL,
      audio_file_id TEXT NOT NULL,
      segment_id TEXT NOT NULL UNIQUE,
      PRIMARY KEY (track_id, audio_file_id)
    )
  ''');

  final rows = await database.customSelect('''
    SELECT track_id, audio_file_id
    FROM audio_files
    WHERE track_id IS NOT NULL
    ORDER BY track_id, audio_file_id
  ''').get();

  final random = Random.secure();
  final createdAt = DateTime.now().toUtc().millisecondsSinceEpoch;

  for (final row in rows) {
    final trackId = row.read<String>('track_id');
    final audioFileId = row.read<String>('audio_file_id');
    final segmentId = _uuidV4(random);

    await database.customStatement(
      '''
      INSERT INTO _v5_segment_map (track_id, audio_file_id, segment_id)
      VALUES (?, ?, ?)
      ''',
      [
        trackId,
        audioFileId,
        segmentId,
      ],
    );

    await database.customStatement(
      '''
      INSERT INTO track_audio_file_segments (
        segment_id, track_id, audio_file_id, cue_sheet_track_id,
        start_sample, end_sample, is_active, created_at
      ) VALUES (?, ?, ?, NULL, NULL, NULL, 1, ?)
      ''',
      [
        segmentId,
        trackId,
        audioFileId,
        createdAt,
      ],
    );
  }
}

String _uuidV4(Random random) {
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
      '${hex.substring(20, 32)}';
}

Future<void> _assertAllLegacySegmentReferencesResolve(
  GeneratedDatabase database,
) async {
  final checks = <({String label, String sql})>[
    (
      label: 'track_metadata',
      sql: '''
        SELECT COUNT(*) AS invalid_count
        FROM track_metadata tm
        WHERE
          (tm.title_source_audio_file_id IS NOT NULL AND NOT EXISTS (
            SELECT 1 FROM _v5_segment_map m
            WHERE m.track_id = tm.track_id
              AND m.audio_file_id = tm.title_source_audio_file_id
          ))
          OR (tm.year_source_audio_file_id IS NOT NULL AND NOT EXISTS (
            SELECT 1 FROM _v5_segment_map m
            WHERE m.track_id = tm.track_id
              AND m.audio_file_id = tm.year_source_audio_file_id
          ))
          OR (tm.genre_source_audio_file_id IS NOT NULL AND NOT EXISTS (
            SELECT 1 FROM _v5_segment_map m
            WHERE m.track_id = tm.track_id
              AND m.audio_file_id = tm.genre_source_audio_file_id
          ))
          OR (tm.comment_source_audio_file_id IS NOT NULL AND NOT EXISTS (
            SELECT 1 FROM _v5_segment_map m
            WHERE m.track_id = tm.track_id
              AND m.audio_file_id = tm.comment_source_audio_file_id
          ))
          OR (tm.artwork_source_audio_file_id IS NOT NULL AND NOT EXISTS (
            SELECT 1 FROM _v5_segment_map m
            WHERE m.track_id = tm.track_id
              AND m.audio_file_id = tm.artwork_source_audio_file_id
          ))
      ''',
    ),
    (
      label: 'track_artists',
      sql: '''
        SELECT COUNT(*) AS invalid_count
        FROM track_artists ta
        WHERE ta.source_audio_file_id IS NOT NULL
          AND NOT EXISTS (
            SELECT 1 FROM _v5_segment_map m
            WHERE m.track_id = ta.track_id
              AND m.audio_file_id = ta.source_audio_file_id
          )
      ''',
    ),
    (
      label: 'track_albums',
      sql: '''
        SELECT COUNT(*) AS invalid_count
        FROM track_albums ta
        WHERE ta.source_audio_file_id IS NOT NULL
          AND NOT EXISTS (
            SELECT 1 FROM _v5_segment_map m
            WHERE m.track_id = ta.track_id
              AND m.audio_file_id = ta.source_audio_file_id
          )
      ''',
    ),
    (
      label: 'track_audio_file_preferences',
      sql: '''
        SELECT COUNT(*) AS invalid_count
        FROM track_audio_file_preferences p
        WHERE NOT EXISTS (
          SELECT 1 FROM _v5_segment_map m
          WHERE m.track_id = p.track_id
            AND m.audio_file_id = p.audio_file_id
        )
      ''',
    ),
    (
      label: 'playback_state',
      sql: '''
        SELECT COUNT(*) AS invalid_count
        FROM playback_state p
        WHERE p.current_audio_file_id IS NOT NULL
          AND NOT EXISTS (
            SELECT 1 FROM _v5_segment_map m
            WHERE m.track_id = p.current_track_id
              AND m.audio_file_id = p.current_audio_file_id
          )
      ''',
    ),
    (
      label: 'playback_queue_items',
      sql: '''
        SELECT COUNT(*) AS invalid_count
        FROM playback_queue_items q
        WHERE q.preferred_audio_file_id IS NOT NULL
          AND NOT EXISTS (
            SELECT 1 FROM _v5_segment_map m
            WHERE m.track_id = q.track_id
              AND m.audio_file_id = q.preferred_audio_file_id
          )
      ''',
    ),
  ];

  for (final check in checks) {
    final row = await database.customSelect(check.sql).getSingle();
    final count = row.read<int>('invalid_count');
    if (count != 0) {
      throw StateError(
        'Cannot migrate v5: ${check.label} contains $count '
        'AudioFile reference(s) without a matching Track segment.',
      );
    }
  }
}

Future<void> _migrateTrackMetadata(
  Migrator migrator,
  SchemaV6Database target,
) async {
  final table = target.trackMetadata;
  await migrator.alterTable(
    TableMigration(
      table,
      newColumns: [
        table.titleSourceSegmentId,
        table.yearSourceSegmentId,
        table.genreSourceSegmentId,
        table.commentSourceSegmentId,
        table.artworkSourceSegmentId,
      ],
      columnTransformer: {
        table.titleSourceSegmentId: CustomExpression<String>(
          '(SELECT segment_id FROM _v5_segment_map '
          'WHERE track_id = track_metadata.track_id '
          'AND audio_file_id = track_metadata.title_source_audio_file_id)',
        ),
        table.yearSourceSegmentId: CustomExpression<String>(
          '(SELECT segment_id FROM _v5_segment_map '
          'WHERE track_id = track_metadata.track_id '
          'AND audio_file_id = track_metadata.year_source_audio_file_id)',
        ),
        table.genreSourceSegmentId: CustomExpression<String>(
          '(SELECT segment_id FROM _v5_segment_map '
          'WHERE track_id = track_metadata.track_id '
          'AND audio_file_id = track_metadata.genre_source_audio_file_id)',
        ),
        table.commentSourceSegmentId: CustomExpression<String>(
          '(SELECT segment_id FROM _v5_segment_map '
          'WHERE track_id = track_metadata.track_id '
          'AND audio_file_id = track_metadata.comment_source_audio_file_id)',
        ),
        table.artworkSourceSegmentId: CustomExpression<String>(
          '(SELECT segment_id FROM _v5_segment_map '
          'WHERE track_id = track_metadata.track_id '
          'AND audio_file_id = track_metadata.artwork_source_audio_file_id)',
        ),
      },
    ),
  );
}

Future<void> _migrateTrackArtists(
  Migrator migrator,
  SchemaV6Database target,
) async {
  final table = target.trackArtists;
  await migrator.alterTable(
    TableMigration(
      table,
      newColumns: [table.sourceSegmentId],
      columnTransformer: {
        table.sourceSegmentId: CustomExpression<String>(
          '(SELECT segment_id FROM _v5_segment_map '
          'WHERE track_id = track_artists.track_id '
          'AND audio_file_id = track_artists.source_audio_file_id)',
        ),
      },
    ),
  );
}

Future<void> _migrateTrackAlbums(
  Migrator migrator,
  SchemaV6Database target,
) async {
  final table = target.trackAlbums;
  await migrator.alterTable(
    TableMigration(
      table,
      newColumns: [table.sourceSegmentId],
      columnTransformer: {
        table.sourceSegmentId: CustomExpression<String>(
          '(SELECT segment_id FROM _v5_segment_map '
          'WHERE track_id = track_albums.track_id '
          'AND audio_file_id = track_albums.source_audio_file_id)',
        ),
      },
    ),
  );
}

Future<void> _migratePlaybackState(
  Migrator migrator,
  SchemaV6Database target,
) async {
  final table = target.playbackState;
  await migrator.alterTable(
    TableMigration(
      table,
      newColumns: [table.currentSegmentId],
      columnTransformer: {
        table.currentSegmentId: CustomExpression<String>(
          '(SELECT segment_id FROM _v5_segment_map '
          'WHERE track_id = playback_state.current_track_id '
          'AND audio_file_id = playback_state.current_audio_file_id)',
        ),
      },
    ),
  );
}

Future<void> _migratePlaybackQueue(
  Migrator migrator,
  SchemaV6Database target,
) async {
  final table = target.playbackQueueItems;
  await migrator.alterTable(
    TableMigration(
      table,
      newColumns: [table.preferredSegmentId],
      columnTransformer: {
        table.preferredSegmentId: CustomExpression<String>(
          '(SELECT segment_id FROM _v5_segment_map '
          'WHERE track_id = playback_queue_items.track_id '
          'AND audio_file_id = playback_queue_items.preferred_audio_file_id)',
        ),
      },
    ),
  );
}

Future<void> _migrateAlbums(
  Migrator migrator,
  SchemaV6Database target,
) async {
  final table = target.albums;
  await migrator.alterTable(
    TableMigration(
      table,
      newColumns: [table.titleOrigin, table.titleSourceCueRevisionId],
      columnTransformer: {
        table.titleOrigin: CustomExpression<String>("'legacy'"),
        table.titleSourceCueRevisionId: CustomExpression<String>('NULL'),
      },
    ),
  );
}

Future<void> _migrateAlbumArtists(
  Migrator migrator,
  SchemaV6Database target,
) async {
  final table = target.albumArtists;
  await migrator.alterTable(
    TableMigration(
      table,
      newColumns: [table.origin, table.sourceCueRevisionId],
      columnTransformer: {
        table.origin: CustomExpression<String>("'legacy'"),
        table.sourceCueRevisionId: CustomExpression<String>('NULL'),
      },
    ),
  );
}

Future<void> _migrateAudioFileLocations(
  Migrator migrator,
  SchemaV6Database target,
) async {
  final table = target.audioFileLocations;
  await migrator.alterTable(
    TableMigration(
      table,
      newColumns: [table.displayName],
      columnTransformer: {
        table.displayName: CustomExpression<String>('NULL'),
      },
    ),
  );
}

Future<void> _migrateAudioFiles(
  Migrator migrator,
  SchemaV6Database target,
) async {
  final table = target.audioFiles;
  await migrator.alterTable(
    TableMigration(
      table,
      newColumns: [table.totalSamples],
      columnTransformer: {
        table.totalSamples: CustomExpression<int>('NULL'),
      },
    ),
  );
}

Future<void> _validateV6Database(GeneratedDatabase database) async {
  final foreignKeyViolations =
      await database.customSelect('PRAGMA foreign_key_check').get();
  if (foreignKeyViolations.isNotEmpty) {
    throw StateError(
      'v5-to-v6 migration produced ${foreignKeyViolations.length} '
      'foreign-key violation(s).',
    );
  }

  final integrity = await database.customSelect('PRAGMA integrity_check').get();
  if (integrity.length != 1 ||
      integrity.single.data.values.single != 'ok') {
    throw StateError(
      'v5-to-v6 migration integrity_check failed: '
      '${integrity.map((row) => row.data.values.join(', ')).join('; ')}',
    );
  }

  final tables = await database.customSelect('''
    SELECT COUNT(*) AS row_count
    FROM sqlite_master
    WHERE type = 'table'
      AND name NOT LIKE 'sqlite_%'
  ''').getSingle();
  if (tables.read<int>('row_count') != 34) {
    throw StateError(
      'Expected 34 tables after migration, got '
      '${tables.read<int>('row_count')}.',
    );
  }

  final indexes = await database.customSelect('''
    SELECT COUNT(*) AS row_count
    FROM sqlite_master
    WHERE type = 'index'
      AND name NOT LIKE 'sqlite_autoindex_%'
  ''').getSingle();
  if (indexes.read<int>('row_count') != 45) {
    throw StateError(
      'Expected 45 indexes after migration, got '
      '${indexes.read<int>('row_count')}.',
    );
  }

  final triggers = await database.customSelect(
    "SELECT COUNT(*) AS row_count FROM sqlite_master WHERE type = 'trigger'",
  ).getSingle();
  if (triggers.read<int>('row_count') != 59) {
    throw StateError(
      'Expected 59 v6 triggers after migration, got '
      '${triggers.read<int>('row_count')}.',
    );
  }
}

Future<int> _pragmaInt(GeneratedDatabase database, String pragma) async {
  final row = await database.customSelect('PRAGMA $pragma').getSingle();
  return row.data.values.single as int;
}
