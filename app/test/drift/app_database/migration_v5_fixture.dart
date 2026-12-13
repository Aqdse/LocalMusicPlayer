import 'package:drift/drift.dart';

/// Populates every v5 table with a representative, FK-valid migration fixture.
///
/// The fixture deliberately contains:
/// - multiple AudioFiles for one Track;
/// - a Track with no AudioFile;
/// - an unassigned AudioFile;
/// - historical and current Locations;
/// - a Location shared by two Sources;
/// - all Source presence states;
/// - all five Track Metadata source columns;
/// - embedded and user provenance;
/// - duplicate Playlist and Queue entries;
/// - a nullable Queue preferred AudioFile;
/// - legacy Track redirect and non-default playback state.
Future<void> populateV5MigrationFixture(GeneratedDatabase database) async {
  await database.customStatement('PRAGMA foreign_keys = ON');

  const statements = <String>[
    '''
    INSERT INTO music_sources (
      source_id, source_uri, normalized_source_uri, display_name,
      source_type, access_status, is_enabled, platform_access_data_json,
      added_at, deleted_at
    ) VALUES
      ('S-1', 'file:///music/main', 'file:///music/main', 'Main Library',
       'folder', 'available', 1, '{"token":"source-one"}', 1000, NULL),
      ('S-2', 'file:///music/single.flac', 'file:///music/single.flac', 'Single File',
       'single_file', 'permission_denied', 0, '{"grant":"source-two"}', 1100, NULL),
      ('S-3', 'file:///music/retired', 'file:///music/retired', 'Retired Source',
       'folder', 'unavailable', 0, NULL, 1200, 9000)
    ''',
    '''
    INSERT INTO source_scan_runs (
      scan_id, source_id, scan_type, status, started_at, updated_at,
      finished_at, files_discovered, files_new, files_changed, error_count
    ) VALUES
      ('SCAN-1', 'S-1', 'full', 'completed', 2000, 3000, 3000, 12, 4, 2, 0),
      ('SCAN-2', 'S-2', 'incremental', 'failed', 2100, 3100, 3100, 3, 0, 1, 1)
    ''',
    '''
    INSERT INTO source_scan_state (
      source_id, last_light_check_at, last_successful_scan_at,
      last_full_scan_at, last_scan_id, resume_checkpoint
    ) VALUES
      ('S-1', 2500, 3000, 3000, 'SCAN-1', '{"cursor":"a1"}'),
      ('S-2', 2600, NULL, NULL, 'SCAN-2', '{"cursor":"b2"}'),
      ('S-3', NULL, NULL, NULL, NULL, NULL)
    ''',
    '''
    INSERT INTO tracks (track_id, created_at, updated_at, record_status)
    VALUES
      ('T-A', 100, 500, 'active'),
      ('T-B', 110, 510, 'active'),
      ('T-C', 120, 520, 'archived'),
      ('T-OLD', 130, 530, 'merged')
    ''',
    '''
    INSERT INTO audio_files (
      audio_file_id, track_id, file_size, modified_at, format, codec,
      duration_ms, bitrate, sample_rate, channels, bit_depth,
      fingerprint_value, fingerprint_algorithm, fingerprint_version,
      fingerprinted_at, created_at, updated_at
    ) VALUES
      ('AF-A1', 'T-A', 12000000, 4000, 'flac', 'flac', 180000, 900000,
       44100, 2, 16, 'hash-a1', 'sha256', '1', 4100, 1000, 4200),
      ('AF-A2', 'T-A', 9000000, 4050, 'flac', 'flac', 180000, 700000,
       48000, 2, 24, NULL, NULL, NULL, NULL, 1010, 4210),
      ('AF-B1', 'T-B', 5000000, 4060, 'mp3', 'mp3', 200000, 320000,
       44100, 2, 16, NULL, NULL, NULL, NULL, 1020, 4220),
      ('AF-ORPHAN', NULL, 7000000, 4070, 'wav', 'pcm', 90000, 1411200,
       44100, 2, 16, NULL, NULL, NULL, NULL, 1030, 4230)
    ''',
    '''
    INSERT INTO audio_file_locations (
      location_id, audio_file_id, location_uri, normalized_uri,
      is_current, valid_from, valid_to
    ) VALUES
      ('LOC-A1-HIST', 'AF-A1', 'file:///old/song-a1.flac',
       'file:///old/song-a1.flac', 0, 1000, 2000),
      ('LOC-A1-CUR', 'AF-A1', 'file:///music/song-a1.flac',
       'file:///music/song-a1.flac', 1, 2000, NULL),
      ('LOC-A2-CUR', 'AF-A2', 'file:///music/song-a2.flac',
       'file:///music/song-a2.flac', 1, 2000, NULL),
      ('LOC-B1-CUR', 'AF-B1', 'file:///music/song-b1.mp3',
       'file:///music/song-b1.mp3', 1, 2000, NULL),
      ('LOC-ORPHAN-CUR', 'AF-ORPHAN', 'file:///music/unassigned.wav',
       'file:///music/unassigned.wav', 1, 2000, NULL)
    ''',
    '''
    INSERT INTO source_audio_files (
      source_id, audio_file_id, location_id, relative_path,
      first_seen_at, last_seen_at, last_scan_id, presence_status
    ) VALUES
      ('S-1', 'AF-A1', 'LOC-A1-CUR', 'song-a1.flac', 2000, 3000, 'SCAN-1', 'present'),
      ('S-2', 'AF-A1', 'LOC-A1-CUR', 'shared/song-a1.flac', 2100, 3100, 'SCAN-2', 'not_seen'),
      ('S-1', 'AF-A1', 'LOC-A1-HIST', 'old/song-a1.flac', 1000, 1900, NULL, 'unknown'),
      ('S-1', 'AF-A2', 'LOC-A2-CUR', 'song-a2.flac', 2000, 3000, 'SCAN-1', 'present'),
      ('S-2', 'AF-B1', 'LOC-B1-CUR', 'song-b1.mp3', 2100, 3100, 'SCAN-2', 'not_seen'),
      ('S-3', 'AF-ORPHAN', 'LOC-ORPHAN-CUR', 'unassigned.wav', 2200, 3200, NULL, 'unknown')
    ''',
    '''
    INSERT INTO artwork_assets (
      artwork_asset_id, storage_path, mime_type, file_size,
      width, height, content_hash, created_at
    ) VALUES
      ('ART-1', 'artwork/one.jpg', 'image/jpeg', 12000, 600, 600, 'art-hash-1', 1500),
      ('ART-2', 'artwork/two.png', 'image/png', 18000, 800, 800, 'art-hash-2', 1510)
    ''',
    '''
    INSERT INTO audio_file_metadata (
      audio_file_id, title, artist, album, track_number, track_total,
      year, artwork_asset_id, cover_mime_type, cover_type,
      extra_metadata_json, read_at
    ) VALUES
      ('AF-A1', 'Embedded A1', 'Artist One', 'Album One', 1, 10,
       2020, 'ART-2', 'image/png', 'front', '{"disc":1}', 5000),
      ('AF-ORPHAN', 'Unassigned Audio', NULL, NULL, NULL, NULL,
       NULL, NULL, NULL, NULL, '{"source":"unassigned"}', 5010)
    ''',
    '''
    INSERT INTO track_metadata (
      track_id, title, title_origin, title_source_audio_file_id,
      year, year_origin, year_source_audio_file_id,
      genre, genre_origin, genre_source_audio_file_id,
      comment, comment_origin, comment_source_audio_file_id,
      artwork_asset_id, artwork_origin, artwork_source_audio_file_id,
      updated_at
    ) VALUES
      ('T-A', 'Embedded Title', 'embedded', 'AF-A1',
       2020, 'embedded', 'AF-A2',
       'Electronic', 'user', NULL,
       'Embedded comment', 'embedded', 'AF-A1',
       'ART-1', 'embedded', 'AF-A2', 6000),
      ('T-B', 'User Title', 'user', NULL,
       NULL, NULL, NULL,
       NULL, NULL, NULL,
       NULL, NULL, NULL,
       NULL, NULL, NULL, 6010)
    ''',
    '''
    INSERT INTO artists (
      artist_id, name, normalized_name, created_at, updated_at
    ) VALUES
      ('ARTIST-1', 'Artist One', 'artist one', 1600, 2600),
      ('ARTIST-2', 'Artist Two', 'artist two', 1610, 2610)
    ''',
    '''
    INSERT INTO albums (
      album_id, title, normalized_title, release_year, release_date,
      album_type, edition, label, catalog_number, created_at, updated_at
    ) VALUES
      ('ALBUM-1', 'Album One', 'album one', 2020, '2020-01-01',
       'album', 'Deluxe', 'Label A', 'CAT-001', 1700, 2700),
      ('ALBUM-2', 'Album Two', 'album two', 2021, NULL,
       NULL, NULL, NULL, NULL, 1710, 2710)
    ''',
    '''
    INSERT INTO track_artists (
      track_id, artist_id, role, position, origin, source_audio_file_id
    ) VALUES
      ('T-A', 'ARTIST-1', 'primary', 0, 'embedded', 'AF-A1'),
      ('T-A', 'ARTIST-2', 'featured', 1, 'user', NULL),
      ('T-B', 'ARTIST-1', 'primary', 0, 'user', NULL)
    ''',
    '''
    INSERT INTO track_albums (
      track_album_id, track_id, album_id, disc_number,
      track_number, origin, source_audio_file_id
    ) VALUES
      ('TA-1', 'T-A', 'ALBUM-1', 1, 1, 'embedded', 'AF-A2'),
      ('TA-2', 'T-B', 'ALBUM-2', 1, 2, 'user', NULL)
    ''',
    '''
    INSERT INTO album_artists (album_id, artist_id, role, position)
    VALUES
      ('ALBUM-1', 'ARTIST-1', 'primary', 0),
      ('ALBUM-1', 'ARTIST-2', 'featured', 1),
      ('ALBUM-2', 'ARTIST-1', 'primary', 0)
    ''',
    '''
    INSERT INTO playlists (
      playlist_id, name, description, created_at, updated_at, is_deleted, deleted_at
    ) VALUES
      ('PL-1', 'Favorites', 'Migration fixture', 1800, 2800, 0, NULL),
      ('PL-2', 'Retired', NULL, 1810, 2810, 1, 2900)
    ''',
    '''
    INSERT INTO playlist_items (
      playlist_item_id, playlist_id, track_id, position, added_at
    ) VALUES
      ('PLI-1', 'PL-1', 'T-A', 0, 3000),
      ('PLI-2', 'PL-1', 'T-A', 1, 3010),
      ('PLI-3', 'PL-1', 'T-B', 2, 3020)
    ''',
    '''
    INSERT INTO tags (tag_id, name, normalized_name, color, created_at, updated_at)
    VALUES
      ('TAG-1', 'Workout', 'workout', '#ff0000', 1900, 2900),
      ('TAG-2', 'Focus', 'focus', '#0000ff', 1910, 2910)
    ''',
    '''
    INSERT INTO track_tags (track_id, tag_id, assigned_at)
    VALUES
      ('T-A', 'TAG-1', 3100),
      ('T-A', 'TAG-2', 3110),
      ('T-B', 'TAG-1', 3120)
    ''',
    '''
    INSERT INTO track_audio_file_preferences (track_id, audio_file_id, selected_at)
    VALUES ('T-A', 'AF-A2', 3200)
    ''',
    '''
    INSERT INTO audio_file_usage_stats (
      audio_file_id, play_count, total_played_ms, last_used_at, updated_at
    ) VALUES
      ('AF-A1', 7, 720000, 3300, 3310),
      ('AF-ORPHAN', 1, 90000, 3320, 3330)
    ''',
    '''
    INSERT INTO settings ("key", value_json, updated_at)
    VALUES
      ('theme', '{"mode":"dark"}', 3400),
      ('audio', '{"volume":0.65,"repeat":"all"}', 3410)
    ''',
    '''
    INSERT INTO playback_state (
      state_id, current_track_id, current_audio_file_id, position_ms,
      volume, repeat_mode, shuffle_enabled, was_playing, updated_at
    ) VALUES (1, 'T-A', 'AF-A2', 12345, 0.65, 'all', 1, 0, 3500)
    ''',
    '''
    INSERT INTO playback_queue_items (
      queue_item_id, track_id, preferred_audio_file_id, position, added_at
    ) VALUES
      ('Q-1', 'T-A', 'AF-A1', 0, 3600),
      ('Q-2', 'T-A', 'AF-A2', 1, 3610),
      ('Q-3', 'T-B', NULL, 2, 3620)
    ''',
    '''
    INSERT INTO track_redirects (old_track_id, canonical_track_id, merged_at, reason)
    VALUES ('T-OLD', 'T-C', 3700, 'duplicate merge')
    ''',
  ];

  for (final statement in statements) {
    await database.customStatement(statement);
  }
}

/// Installs the raw-SQL triggers that the real v5 application creates.
///
/// Drift's generated v5 schema snapshot does not contain these triggers, so
/// migration regression tests must install them explicitly before upgrading.
Future<void> installV5PlaybackTriggers(GeneratedDatabase database) async {
  await database.customStatement('''
    CREATE TRIGGER IF NOT EXISTS clear_playback_state_before_track_delete
    BEFORE DELETE ON tracks
    FOR EACH ROW
    BEGIN
      UPDATE playback_state
      SET
        current_track_id = NULL,
        current_audio_file_id = NULL
      WHERE current_track_id = OLD.track_id;
    END;
  ''');

  await database.customStatement('''
    CREATE TRIGGER IF NOT EXISTS clear_playback_audio_file_before_delete
    BEFORE DELETE ON audio_files
    FOR EACH ROW
    BEGIN
      UPDATE playback_state
      SET current_audio_file_id = NULL
      WHERE current_audio_file_id = OLD.audio_file_id
        AND current_track_id = OLD.track_id;
    END;
  ''');
}

/// Changes the populated fixture to the valid v5 state where the Track is
/// selected but no AudioFile is selected.
Future<void> setV5PlaybackTrackWithoutAudioFile(GeneratedDatabase database) async {
  await database.customStatement('''
    UPDATE playback_state
    SET current_audio_file_id = NULL
    WHERE state_id = 1
  ''');
}

/// Changes the populated fixture to the valid v5 state with no playback item.
Future<void> clearV5PlaybackSelection(GeneratedDatabase database) async {
  await database.customStatement('''
    UPDATE playback_state
    SET current_track_id = NULL,
        current_audio_file_id = NULL
    WHERE state_id = 1
  ''');
}
