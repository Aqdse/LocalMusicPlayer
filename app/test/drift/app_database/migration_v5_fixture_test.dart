import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'generated/schema_v5.dart' as v5;
import 'migration_v5_fixture.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('populated v5 migration fixture covers every table and is valid', () async {
    final schema = await verifier.schemaAt(5);
    final oldDatabase = v5.DatabaseAtV5(schema.newConnection());
    final rawDatabase = oldDatabase;

    try {
      await populateV5MigrationFixture(rawDatabase);
      await installV5PlaybackTriggers(rawDatabase);

      const expectedTables = <String>[
        'music_sources',
        'source_scan_runs',
        'source_scan_state',
        'tracks',
        'audio_files',
        'audio_file_locations',
        'source_audio_files',
        'artwork_assets',
        'audio_file_metadata',
        'track_metadata',
        'artists',
        'albums',
        'track_artists',
        'track_albums',
        'album_artists',
        'playlists',
        'playlist_items',
        'tags',
        'track_tags',
        'track_audio_file_preferences',
        'audio_file_usage_stats',
        'settings',
        'playback_state',
        'playback_queue_items',
        'track_redirects',
      ];

      for (final table in expectedTables) {
        final count = (await rawDatabase.customSelect('SELECT COUNT(*) AS row_count FROM $table').get())
            .first.data['row_count'] as int;
        expect(count, greaterThan(0), reason: '$table must contain fixture data');
      }

      expect(
        await rawDatabase.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
        reason: 'the populated v5 fixture must satisfy every foreign key',
      );
      expect(
        (await rawDatabase.customSelect('PRAGMA integrity_check').get()).first.data['integrity_check'],
        'ok',
      );
      expect(
        (await rawDatabase.customSelect('PRAGMA foreign_keys').get()).first.data['foreign_keys'],
        1,
      );

      final triggerRows = await rawDatabase.customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'trigger' ORDER BY name",
      ).get();
      final triggerNames = triggerRows
          .map((row) => row.data['name'] as String)
          .toList();

      expect(
        triggerNames,
        containsAll([
          'clear_playback_state_before_track_delete',
          'clear_playback_audio_file_before_delete',
        ]),
      );
      expect(triggerNames, hasLength(2));
    } finally {
      await oldDatabase.close();
    }
  });

  test('v5 fixture supports NULL playback AudioFile and empty selection states', () async {
    final schema = await verifier.schemaAt(5);
    final oldDatabase = v5.DatabaseAtV5(schema.newConnection());
    final rawDatabase = oldDatabase;

    try {
      await populateV5MigrationFixture(rawDatabase);
      await setV5PlaybackTrackWithoutAudioFile(rawDatabase);

      final trackWithoutFile = (await rawDatabase.customSelect(
        'SELECT current_track_id, current_audio_file_id '
        'FROM playback_state WHERE state_id = 1',
      ).get()).first.data;

      expect(trackWithoutFile['current_track_id'], 'T-A');
      expect(trackWithoutFile['current_audio_file_id'], isNull);

      await clearV5PlaybackSelection(rawDatabase);

      final emptySelection = (await rawDatabase.customSelect(
        'SELECT current_track_id, current_audio_file_id '
        'FROM playback_state WHERE state_id = 1',
      ).get()).first.data;

      expect(emptySelection['current_track_id'], isNull);
      expect(emptySelection['current_audio_file_id'], isNull);
      expect(await rawDatabase.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    } finally {
      await oldDatabase.close();
    }
  });
}
