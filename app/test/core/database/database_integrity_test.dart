import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_database_integrity_test_',
    );

    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );

    await database.customSelect('SELECT 1').get();
  });

  tearDown(() async {
    await database.close();

    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<void> insertTrack(String id) async {
    await database.customStatement(
      '''
      INSERT INTO tracks (track_id, created_at, updated_at)
      VALUES (?, ?, ?)
      ''',
      [id, 1000, 1000],
    );
  }

  Future<void> insertAudioFile(String id, String trackId) async {
    await database.customStatement(
      '''
      INSERT INTO audio_files (
        audio_file_id, track_id, created_at, updated_at
      )
      VALUES (?, ?, ?, ?)
      ''',
      [id, trackId, 1000, 1000],
    );
  }

  Future<void> insertPlaylist(String id) async {
    await database.customStatement(
      '''
      INSERT INTO playlists (
        playlist_id, name, created_at, updated_at
      )
      VALUES (?, ?, ?, ?)
      ''',
      [id, 'Playlist $id', 1000, 1000],
    );
  }

  test(
    'Track audio file preference accepts a file of the same Track',
    () async {
      await insertTrack('track-1');
      await insertAudioFile('audio-1', 'track-1');

      await database.customStatement(
        '''
      INSERT INTO track_audio_file_preferences (
        track_id, audio_file_id, selected_at
      )
      VALUES (?, ?, ?)
      ''',
        ['track-1', 'audio-1', 1000],
      );

      final result = await database
          .customSelect(
            'SELECT COUNT(*) AS count FROM track_audio_file_preferences',
          )
          .get();

      expect(result.single.read<int>('count'), 1);
    },
  );

  test('rejects a partial Audio File fingerprint', () async {
    await insertTrack('track-1');
    await insertAudioFile('audio-1', 'track-1');

    await expectLater(
      database.customStatement(
        '''
        UPDATE audio_files
        SET fingerprint_value = ?
        WHERE audio_file_id = ?
        ''',
        ['fingerprint-data', 'audio-1'],
      ),
      throwsA(anything),
    );

    final audioFile = await database.audioFilesDao.getById('audio-1');

    expect(audioFile, isNotNull);
    expect(audioFile!.fingerprintValue, isNull);
    expect(audioFile.fingerprintAlgorithm, isNull);
    expect(audioFile.fingerprintVersion, isNull);
    expect(audioFile.fingerprintedAt, isNull);
  });

  test('Audio File can have only one current location', () async {
    await insertTrack('track-1');
    await insertAudioFile('audio-1', 'track-1');

    await database.customStatement(
      '''
      INSERT INTO audio_file_locations (
        location_id,
        audio_file_id,
        location_uri,
        normalized_uri,
        is_current,
        valid_from,
        valid_to
      )
      VALUES (?, ?, ?, ?, ?, ?, ?)
      ''',
      [
        'location-1',
        'audio-1',
        '/music/old.mp3',
        '/music/old.mp3',
        0,
        1000,
        2000,
      ],
    );

    await database.customStatement(
      '''
      INSERT INTO audio_file_locations (
        location_id,
        audio_file_id,
        location_uri,
        normalized_uri,
        is_current,
        valid_from,
        valid_to
      )
      VALUES (?, ?, ?, ?, ?, ?, ?)
      ''',
      [
        'location-2',
        'audio-1',
        '/music/new.mp3',
        '/music/new.mp3',
        1,
        2000,
        null,
      ],
    );

    await expectLater(
      database.customStatement(
        '''
        INSERT INTO audio_file_locations (
          location_id,
          audio_file_id,
          location_uri,
          normalized_uri,
          is_current,
          valid_from,
          valid_to
        )
        VALUES (?, ?, ?, ?, ?, ?, ?)
        ''',
        [
          'location-3',
          'audio-1',
          '/music/another.mp3',
          '/music/another.mp3',
          1,
          3000,
          null,
        ],
      ),
      throwsA(anything),
    );
  });

  test(
    'Different Audio Files cannot share the same current location',
    () async {
      await insertTrack('track-1');
      await insertTrack('track-2');
      await insertAudioFile('audio-1', 'track-1');
      await insertAudioFile('audio-2', 'track-2');

      await database.customStatement(
        '''
      INSERT INTO audio_file_locations (
        location_id,
        audio_file_id,
        location_uri,
        normalized_uri,
        is_current,
        valid_from,
        valid_to
      )
      VALUES (?, ?, ?, ?, ?, ?, ?)
      ''',
        [
          'location-1',
          'audio-1',
          '/music/song.mp3',
          '/music/song.mp3',
          1,
          1000,
          null,
        ],
      );

      await expectLater(
        database.customStatement(
          '''
        INSERT INTO audio_file_locations (
          location_id,
          audio_file_id,
          location_uri,
          normalized_uri,
          is_current,
          valid_from,
          valid_to
        )
        VALUES (?, ?, ?, ?, ?, ?, ?)
        ''',
          [
            'location-2',
            'audio-2',
            '/music/song.mp3',
            '/music/song.mp3',
            1,
            1000,
            null,
          ],
        ),
        throwsA(anything),
      );
    },
  );

  test(
    'Track cannot prefer an Audio File belonging to another Track',
    () async {
      await insertTrack('track-1');
      await insertTrack('track-2');
      await insertAudioFile('audio-1', 'track-1');

      await expectLater(
        database.customStatement(
          '''
        INSERT INTO track_audio_file_preferences (
          track_id, audio_file_id, selected_at
        )
        VALUES (?, ?, ?)
        ''',
          ['track-2', 'audio-1', 1000],
        ),
        throwsA(anything),
      );
    },
  );

  test('Audio File usage statistics reject negative play count', () async {
    await insertTrack('track-1');
    await insertAudioFile('audio-1', 'track-1');

    await expectLater(
      database.customStatement(
        '''
        INSERT INTO audio_file_usage_stats (
          audio_file_id, play_count, updated_at
        )
        VALUES (?, ?, ?)
        ''',
        ['audio-1', -1, 1000],
      ),
      throwsA(anything),
    );
  });

  test('Audio File usage statistics accept valid aggregate data', () async {
    await insertTrack('track-1');
    await insertAudioFile('audio-1', 'track-1');

    await database.customStatement(
      '''
      INSERT INTO audio_file_usage_stats (
        audio_file_id, play_count, last_used_at, updated_at
      )
      VALUES (?, ?, ?, ?)
      ''',
      ['audio-1', 15, 2000, 2000],
    );

    final result = await database.customSelect('''
      SELECT play_count
      FROM audio_file_usage_stats
      WHERE audio_file_id = 'audio-1'
      ''').get();

    expect(result.single.read<int>('play_count'), 15);
  });

  test('Settings can be inserted and updated', () async {
    await database.customStatement(
      '''
      INSERT INTO settings ("key", value_json, updated_at)
      VALUES (?, ?, ?)
      ''',
      ['theme', '"dark"', 1000],
    );

    await database.customStatement(
      '''
      UPDATE settings
      SET value_json = ?, updated_at = ?
      WHERE "key" = ?
      ''',
      ['"light"', 2000, 'theme'],
    );

    final result = await database.customSelect('''
      SELECT value_json
      FROM settings
      WHERE "key" = 'theme'
      ''').get();

    expect(result.single.read<String>('value_json'), '"light"');
  });

  test('Playback state accepts a valid Track and Audio File pair', () async {
    await insertTrack('track-1');
    await insertAudioFile('audio-1', 'track-1');

    await database.customStatement(
      '''
      INSERT INTO playback_state (
        state_id,
        current_track_id,
        current_audio_file_id,
        position_ms,
        volume,
        repeat_mode,
        shuffle_enabled,
        was_playing,
        updated_at
      )
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''',
      [1, 'track-1', 'audio-1', 5000, 0.8, 'off', 0, 0, 1000],
    );

    final result = await database
        .customSelect(
          'SELECT current_track_id FROM playback_state WHERE state_id = 1',
        )
        .get();

    expect(result.single.read<String>('current_track_id'), 'track-1');
  });

  test('Playback state rejects a volume greater than one', () async {
    await expectLater(
      database.customStatement(
        '''
        INSERT INTO playback_state (
          state_id, volume, updated_at
        )
        VALUES (?, ?, ?)
        ''',
        [1, 1.5, 1000],
      ),
      throwsA(anything),
    );
  });

  test('Playback state rejects an invalid repeat mode', () async {
    await expectLater(
      database.customStatement(
        '''
        INSERT INTO playback_state (
          state_id, repeat_mode, updated_at
        )
        VALUES (?, ?, ?)
        ''',
        [1, 'invalid', 1000],
      ),
      throwsA(anything),
    );
  });

  test(
    'Playback state rejects an Audio File belonging to another Track',
    () async {
      await insertTrack('track-1');
      await insertTrack('track-2');
      await insertAudioFile('audio-1', 'track-1');

      await expectLater(
        database.customStatement(
          '''
        INSERT INTO playback_state (
          state_id,
          current_track_id,
          current_audio_file_id,
          updated_at
        )
        VALUES (?, ?, ?, ?)
        ''',
          [1, 'track-2', 'audio-1', 1000],
        ),
        throwsA(anything),
      );
    },
  );

  test('Playback state allows only one singleton row', () async {
    await database.customStatement(
      '''
      INSERT INTO playback_state (state_id, updated_at)
      VALUES (?, ?)
      ''',
      [1, 1000],
    );

    await expectLater(
      database.customStatement(
        '''
        INSERT INTO playback_state (state_id, updated_at)
        VALUES (?, ?)
        ''',
        [2, 2000],
      ),
      throwsA(anything),
    );
  });

  test('Playback queue allows duplicate Tracks', () async {
    await insertTrack('track-1');

    await database.customStatement(
      '''
      INSERT INTO playback_queue_items (
        queue_item_id, track_id, position, added_at
      )
      VALUES (?, ?, ?, ?)
      ''',
      ['queue-1', 'track-1', 0, 1000],
    );

    await database.customStatement(
      '''
      INSERT INTO playback_queue_items (
        queue_item_id, track_id, position, added_at
      )
      VALUES (?, ?, ?, ?)
      ''',
      ['queue-2', 'track-1', 1, 1000],
    );

    final result = await database
        .customSelect('SELECT COUNT(*) AS count FROM playback_queue_items')
        .get();

    expect(result.single.read<int>('count'), 2);
  });

  test('Playback queue positions must be unique', () async {
    await insertTrack('track-1');
    await insertTrack('track-2');

    await database.customStatement(
      '''
      INSERT INTO playback_queue_items (
        queue_item_id, track_id, position, added_at
      )
      VALUES (?, ?, ?, ?)
      ''',
      ['queue-1', 'track-1', 0, 1000],
    );

    await expectLater(
      database.customStatement(
        '''
        INSERT INTO playback_queue_items (
          queue_item_id, track_id, position, added_at
        )
        VALUES (?, ?, ?, ?)
        ''',
        ['queue-2', 'track-2', 0, 1000],
      ),
      throwsA(anything),
    );
  });

  test(
    'Playback queue rejects an Audio File belonging to another Track',
    () async {
      await insertTrack('track-1');
      await insertTrack('track-2');
      await insertAudioFile('audio-1', 'track-1');

      await expectLater(
        database.customStatement(
          '''
        INSERT INTO playback_queue_items (
          queue_item_id,
          track_id,
          preferred_audio_file_id,
          position,
          added_at
        )
        VALUES (?, ?, ?, ?, ?)
        ''',
          ['queue-1', 'track-2', 'audio-1', 0, 1000],
        ),
        throwsA(anything),
      );
    },
  );

  test('Track redirect cannot point to itself', () async {
    await insertTrack('track-1');

    await expectLater(
      database.customStatement(
        '''
        INSERT INTO track_redirects (
          old_track_id, canonical_track_id, merged_at
        )
        VALUES (?, ?, ?)
        ''',
        ['track-1', 'track-1', 1000],
      ),
      throwsA(anything),
    );
  });

  test('Track redirect requires both Tracks to exist', () async {
    await insertTrack('track-1');

    await expectLater(
      database.customStatement(
        '''
        INSERT INTO track_redirects (
          old_track_id, canonical_track_id, merged_at
        )
        VALUES (?, ?, ?)
        ''',
        ['track-1', 'missing-track', 1000],
      ),
      throwsA(anything),
    );
  });

  test('Deleting a Track cascades its user tags', () async {
    await insertTrack('track-1');

    await database.customStatement(
      '''
      INSERT INTO tags (
        tag_id, name, normalized_name, created_at, updated_at
      )
      VALUES (?, ?, ?, ?, ?)
      ''',
      ['tag-1', 'Favorite', 'favorite', 1000, 1000],
    );

    await database.customStatement(
      '''
      INSERT INTO track_tags (track_id, tag_id, assigned_at)
      VALUES (?, ?, ?)
      ''',
      ['track-1', 'tag-1', 1000],
    );

    await database.customStatement(
      "DELETE FROM tracks WHERE track_id = 'track-1'",
    );

    final result = await database
        .customSelect('SELECT COUNT(*) AS count FROM track_tags')
        .get();

    expect(result.single.read<int>('count'), 0);
  });

  test('Deleting a Track referenced by a Playlist is restricted', () async {
    await insertTrack('track-1');
    await insertPlaylist('playlist-1');

    await database.customStatement(
      '''
      INSERT INTO playlist_items (
        playlist_item_id, playlist_id, track_id, position, added_at
      )
      VALUES (?, ?, ?, ?, ?)
      ''',
      ['item-1', 'playlist-1', 'track-1', 0, 1000],
    );

    await expectLater(
      database.customStatement("DELETE FROM tracks WHERE track_id = 'track-1'"),
      throwsA(anything),
    );
  });

  test('Deleting an Audio File cascades its usage statistics', () async {
    await insertTrack('track-1');
    await insertAudioFile('audio-1', 'track-1');

    await database.customStatement(
      '''
      INSERT INTO audio_file_usage_stats (
        audio_file_id, play_count, updated_at
      )
      VALUES (?, ?, ?)
      ''',
      ['audio-1', 5, 1000],
    );

    await database.customStatement(
      "DELETE FROM audio_files WHERE audio_file_id = 'audio-1'",
    );

    final result = await database
        .customSelect('SELECT COUNT(*) AS count FROM audio_file_usage_stats')
        .get();

    expect(result.single.read<int>('count'), 0);
  });

  test('Deleting an Audio File selected as preferred is restricted', () async {
    await insertTrack('track-1');
    await insertAudioFile('audio-1', 'track-1');

    await database.customStatement(
      '''
      INSERT INTO track_audio_file_preferences (
        track_id, audio_file_id, selected_at
      )
      VALUES (?, ?, ?)
      ''',
      ['track-1', 'audio-1', 1000],
    );

    await expectLater(
      database.customStatement(
        "DELETE FROM audio_files WHERE audio_file_id = 'audio-1'",
      ),
      throwsA(anything),
    );
  });
}
