import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:local_music_player/core/database/schema_v5_to_v6_migration.dart';
import 'package:local_music_player/core/database/schema_v6_database.dart';
import 'generated/schema.dart';
import 'generated/schema_v5.dart' as v5;
import 'migration_v5_fixture.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('populated v5 database migrates atomically to v6 without data loss', () async {
    final schema = await verifier.schemaAt(5);
    final oldDatabase = v5.DatabaseAtV5(schema.newConnection());
    final target = SchemaV6Database(NativeDatabase.memory());

    try {
      await populateV5MigrationFixture(oldDatabase);
      await installV5PlaybackTriggers(oldDatabase);

      await migrateV5DatabaseToV6(
        database: oldDatabase,
        target: target,
      );

      expect(await _pragma(oldDatabase, 'user_version'), 6);
      expect(await _pragma(oldDatabase, 'foreign_keys'), 1);
      expect(await _count(oldDatabase, 'audio_files'), 4);
      expect(await _count(oldDatabase, 'track_audio_file_segments'), 3);
      expect(await _count(oldDatabase, 'track_segment_preferences'), 1);
      expect(
        await oldDatabase.customSelect(
          "SELECT COUNT(*) AS row_count FROM sqlite_master "
          "WHERE type = 'table' AND name = 'track_audio_file_preferences'",
        ).getSingle().then((row) => row.read<int>('row_count')),
        0,
      );
      expect(await _count(oldDatabase, 'playlist_items'), 3);
      expect(await _count(oldDatabase, 'track_tags'), 3);
      expect(await _count(oldDatabase, 'track_redirects'), 1);
      expect(await _count(oldDatabase, 'cue_sheets'), 0);
      expect(await _count(oldDatabase, 'cue_sheet_revisions'), 0);
      expect(await _count(oldDatabase, 'source_cue_sheets'), 0);
      expect(await _count(oldDatabase, 'cue_sheet_file_references'), 0);
      expect(await _count(oldDatabase, 'source_cue_sheet_file_resolutions'), 0);
      expect(await _count(oldDatabase, 'cue_sheet_audio_files'), 0);
      expect(await _count(oldDatabase, 'active_cue_sheet_audio_files'), 0);
      expect(await _count(oldDatabase, 'cue_sheet_tracks'), 0);

      final audioFileColumns = await oldDatabase
          .customSelect('PRAGMA table_info(audio_files)')
          .get();
      expect(
        audioFileColumns.map((row) => row.read<String>('name')),
        contains('total_samples'),
      );
      expect(
        audioFileColumns.map((row) => row.read<String>('name')),
        isNot(contains('track_id')),
      );

      final segments = await oldDatabase.customSelect('''
        SELECT track_id, audio_file_id, segment_id, is_active,
               start_sample, end_sample, cue_sheet_track_id
        FROM track_audio_file_segments
        ORDER BY track_id, audio_file_id
      ''').get();
      expect(
        segments.map((row) => '${row.read<String>('track_id')}:'
            '${row.read<String>('audio_file_id')}').toSet(),
        equals({'T-A:AF-A1', 'T-A:AF-A2', 'T-B:AF-B1'}),
      );
      for (final row in segments) {
        expect(row.read<int>('is_active'), 1);
        expect(row.readNullable<int>('start_sample'), isNull);
        expect(row.readNullable<int>('end_sample'), isNull);
        expect(row.readNullable<String>('cue_sheet_track_id'), isNull);
      }

      final orphanSegments = await oldDatabase.customSelect('''
        SELECT COUNT(*) AS row_count
        FROM track_audio_file_segments
        WHERE audio_file_id = 'AF-ORPHAN'
      ''').getSingle();
      expect(orphanSegments.read<int>('row_count'), 0);

      final metadata = await oldDatabase.customSelect('''
        SELECT
          tm.title_source_segment_id,
          tm.year_source_segment_id,
          tm.genre_source_segment_id,
          tm.comment_source_segment_id,
          tm.artwork_source_segment_id,
          title.audio_file_id AS title_audio_file_id,
          year.audio_file_id AS year_audio_file_id,
          comment.audio_file_id AS comment_audio_file_id,
          artwork.audio_file_id AS artwork_audio_file_id
        FROM track_metadata tm
        LEFT JOIN track_audio_file_segments title
          ON title.segment_id = tm.title_source_segment_id
        LEFT JOIN track_audio_file_segments year
          ON year.segment_id = tm.year_source_segment_id
        LEFT JOIN track_audio_file_segments comment
          ON comment.segment_id = tm.comment_source_segment_id
        LEFT JOIN track_audio_file_segments artwork
          ON artwork.segment_id = tm.artwork_source_segment_id
        WHERE tm.track_id = 'T-A'
      ''').getSingle();
      expect(metadata.read<String>('title_audio_file_id'), 'AF-A1');
      expect(metadata.read<String>('year_audio_file_id'), 'AF-A2');
      expect(metadata.read<String>('comment_audio_file_id'), 'AF-A1');
      expect(metadata.read<String>('artwork_audio_file_id'), 'AF-A2');
      expect(metadata.readNullable<String>('genre_source_segment_id'), isNull);

      final preference = await oldDatabase.customSelect('''
        SELECT s.audio_file_id
        FROM track_segment_preferences p
        JOIN track_audio_file_segments s
          ON s.segment_id = p.segment_id
         AND s.track_id = p.track_id
        WHERE p.track_id = 'T-A'
      ''').getSingle();
      expect(preference.read<String>('audio_file_id'), 'AF-A2');

      final artistSources = await oldDatabase.customSelect("""
        SELECT ta.origin, s.audio_file_id
        FROM track_artists ta
        LEFT JOIN track_audio_file_segments s
          ON s.segment_id = ta.source_segment_id
         AND s.track_id = ta.track_id
        ORDER BY ta.role
      """).get();
      expect(
        artistSources.map((row) => row.read<String>('origin')).toSet(),
        containsAll({'embedded', 'user'}),
      );
      expect(
        artistSources.where((row) => row.read<String>('origin') == 'embedded')
            .single.read<String>('audio_file_id'),
        'AF-A1',
      );

      final albumSources = await oldDatabase.customSelect("""
        SELECT ta.origin, s.audio_file_id
        FROM track_albums ta
        LEFT JOIN track_audio_file_segments s
          ON s.segment_id = ta.source_segment_id
         AND s.track_id = ta.track_id
        WHERE ta.track_id = 'T-A'
      """).getSingle();
      expect(albumSources.read<String>('origin'), 'embedded');
      expect(albumSources.read<String>('audio_file_id'), 'AF-A2');

      final playback = await oldDatabase.customSelect('''
        SELECT s.audio_file_id
        FROM playback_state p
        LEFT JOIN track_audio_file_segments s
          ON s.segment_id = p.current_segment_id
         AND s.track_id = p.current_track_id
        WHERE p.state_id = 1
      ''').getSingle();
      expect(playback.read<String>('audio_file_id'), 'AF-A2');

      final queue = await oldDatabase.customSelect('''
        SELECT q.queue_item_id, s.audio_file_id
        FROM playback_queue_items q
        LEFT JOIN track_audio_file_segments s
          ON s.segment_id = q.preferred_segment_id
         AND s.track_id = q.track_id
        ORDER BY q.position
      ''').get();
      expect(queue.map((row) => row.readNullable<String>('audio_file_id')).toList(),
          ['AF-A1', 'AF-A2', null]);

      expect(
        await oldDatabase.customSelect(
          "SELECT title_origin FROM albums WHERE album_id = 'ALBUM-1'",
        ).getSingle().then((row) => row.read<String>('title_origin')),
        'legacy',
      );
      expect(
        await oldDatabase.customSelect(
          "SELECT COUNT(*) AS row_count FROM album_artists WHERE origin = 'legacy'",
        ).getSingle().then((row) => row.read<int>('row_count')),
        3,
      );
      expect(
        await oldDatabase.customSelect(
          'SELECT COUNT(*) AS row_count FROM audio_file_locations '
          'WHERE display_name IS NOT NULL',
        ).getSingle().then((row) => row.read<int>('row_count')),
        0,
      );

      expect(
        await oldDatabase.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
      expect(
        await oldDatabase.customSelect('PRAGMA integrity_check').getSingle()
            .then((row) => row.data.values.single),
        'ok',
      );
    } finally {
      await oldDatabase.close();
      await target.close();
    }
  });

  test('failed v5 migration rolls back schema, data and user_version', () async {
    final schema = await verifier.schemaAt(5);
    final oldDatabase = v5.DatabaseAtV5(schema.newConnection());
    final target = SchemaV6Database(NativeDatabase.memory());

    try {
      await populateV5MigrationFixture(oldDatabase);
      await installV5PlaybackTriggers(oldDatabase);

      // Deliberately create a broken legacy provenance reference. The
      // migration must reject it before any v5 table is replaced.
      await oldDatabase.customStatement('PRAGMA foreign_keys = OFF');
      await oldDatabase.customStatement('''
        UPDATE track_metadata
        SET title_source_audio_file_id = 'AF-MISSING'
        WHERE track_id = 'T-A'
      ''');
      await oldDatabase.customStatement('PRAGMA foreign_keys = ON');

      await expectLater(
        migrateV5DatabaseToV6(
          database: oldDatabase,
          target: target,
        ),
        throwsA(isA<StateError>()),
      );

      expect(await _pragma(oldDatabase, 'user_version'), 5);
      expect(await _pragma(oldDatabase, 'foreign_keys'), 1);
      expect(await _count(oldDatabase, 'audio_files'), 4);
      expect(
        await oldDatabase.customSelect(
          "SELECT COUNT(*) AS row_count FROM sqlite_master "
          "WHERE type = 'table' AND name = 'track_audio_file_segments'",
        ).getSingle().then((row) => row.read<int>('row_count')),
        0,
      );

      final audioFileColumns = await oldDatabase
          .customSelect('PRAGMA table_info(audio_files)')
          .get();
      expect(
        audioFileColumns.map((row) => row.read<String>('name')),
        contains('track_id'),
      );
      expect(
        audioFileColumns.map((row) => row.read<String>('name')),
        isNot(contains('total_samples')),
      );

      final originalReference = await oldDatabase.customSelect('''
        SELECT title_source_audio_file_id
        FROM track_metadata
        WHERE track_id = 'T-A'
      ''').getSingle();
      expect(
        originalReference.read<String>('title_source_audio_file_id'),
        'AF-MISSING',
      );
      expect(
        await oldDatabase.customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name = 'track_segment_preferences'",
        ).get(),
        isEmpty,
      );
    } finally {
      await oldDatabase.close();
      await target.close();
    }
  });
}

Future<int> _count(GeneratedDatabase database, String table) async {
  final row = await database
      .customSelect('SELECT COUNT(*) AS row_count FROM $table')
      .getSingle();
  return row.read<int>('row_count');
}

Future<int> _pragma(GeneratedDatabase database, String name) async {
  final row = await database.customSelect('PRAGMA $name').getSingle();
  return row.data.values.single as int;
}
