
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_database_test_',
    );

    database = AppDatabase(
      openConnection(
        supportDirectoryProvider: () async => tempDirectory,
      ),
    );

    await database.customSelect('SELECT 1').get();
  });

  tearDown(() async {
    await database.close();

    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<void> insertSource() async {
    await database.customStatement(
      '''
      INSERT INTO music_sources (
        source_id, source_uri, normalized_source_uri,
        display_name, source_type, access_status, added_at
      )
      VALUES (?, ?, ?, ?, ?, ?, ?)
      ''',
      [
        'source-1',
        'file:///music',
        'file:///music',
        'Music',
        'folder',
        'available',
        1000,
      ],
    );
  }

  Future<void> insertTrack(String trackId) async {
    await database.customStatement(
      '''
      INSERT INTO tracks (track_id, created_at, updated_at)
      VALUES (?, ?, ?)
      ''',
      [trackId, 1000, 1000],
    );
  }

  Future<void> insertAudioFile({
    required String audioFileId,
    String? trackId,
  }) async {
    await database.customStatement(
      '''
      INSERT INTO audio_files (
        audio_file_id, track_id, created_at, updated_at
      )
      VALUES (?, ?, ?, ?)
      ''',
      [audioFileId, trackId, 1000, 1000],
    );
  }

  Future<void> insertArtist(String artistId) async {
    await database.customStatement(
      '''
      INSERT INTO artists (
        artist_id, name, normalized_name, created_at, updated_at
      )
      VALUES (?, ?, ?, ?, ?)
      ''',
      [artistId, 'Artist $artistId', 'artist $artistId', 1000, 1000],
    );
  }

  Future<void> insertAlbum(String albumId) async {
    await database.customStatement(
      '''
      INSERT INTO albums (
        album_id, title, normalized_title, created_at, updated_at
      )
      VALUES (?, ?, ?, ?, ?)
      ''',
      [albumId, 'Album $albumId', 'album $albumId', 1000, 1000],
    );
  }

  Future<void> insertPlaylist(String playlistId) async {
    await database.customStatement(
      '''
      INSERT INTO playlists (
        playlist_id, name, created_at, updated_at
      )
      VALUES (?, ?, ?, ?)
      ''',
      [playlistId, 'Playlist $playlistId', 1000, 1000],
    );
  }

  Future<void> insertTag(String tagId) async {
    await database.customStatement(
      '''
      INSERT INTO tags (
        tag_id, name, normalized_name, created_at, updated_at
      )
      VALUES (?, ?, ?, ?, ?)
      ''',
      [tagId, 'Tag $tagId', 'tag $tagId', 1000, 1000],
    );
  }

  test('AppDatabase opens SQLite and executes a query', () async {
    final result = await database.customSelect(
      'SELECT 1 AS value',
    ).get();

    expect(result.single.read<int>('value'), 1);
  });

  test('All twenty-five schema tables exist', () async {
    final result = await database.customSelect(
      '''
      SELECT name FROM sqlite_master
      WHERE type = 'table'
      ORDER BY name
      ''',
    ).get();

    final tableNames = result
        .map((row) => row.read<String>('name'))
        .toSet();

    expect(tableNames, containsAll([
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
    ]));

    expect(tableNames.length, 25);
  });

  test('SQLite foreign key enforcement is enabled', () async {
    final result = await database.customSelect(
      'PRAGMA foreign_keys',
    ).get();

    expect(result.single.read<int>('foreign_keys'), 1);
  });

  test('Source scan cannot reference a nonexistent source', () async {
    await expectLater(
      database.customStatement(
        '''
        INSERT INTO source_scan_runs (
          scan_id, source_id, scan_type, status, updated_at
        )
        VALUES (?, ?, ?, ?, ?)
        ''',
        ['scan-1', 'missing-source', 'full', 'queued', 1000],
      ),
      throwsA(anything),
    );
  });

  test('Invalid source type is rejected', () async {
    await expectLater(
      database.customStatement(
        '''
        INSERT INTO music_sources (
          source_id, source_uri, normalized_source_uri,
          display_name, source_type, access_status, added_at
        )
        VALUES (?, ?, ?, ?, ?, ?, ?)
        ''',
        [
          'source-1',
          'file:///music',
          'file:///music',
          'Music',
          'invalid',
          'available',
          1000,
        ],
      ),
      throwsA(anything),
    );
  });

  test('Audio File cannot reference a nonexistent Track', () async {
    await expectLater(
      insertAudioFile(
        audioFileId: 'audio-1',
        trackId: 'missing-track',
      ),
      throwsA(anything),
    );
  });

  test('Two current locations cannot have the same normalized URI', () async {
    await insertAudioFile(audioFileId: 'audio-1');

    await database.customStatement(
      '''
      INSERT INTO audio_file_locations (
        location_id, audio_file_id, location_uri,
        normalized_uri, is_current, valid_from
      )
      VALUES (?, ?, ?, ?, ?, ?)
      ''',
      ['location-1', 'audio-1', '/music/a.mp3', '/music/a.mp3', 1, 1000],
    );

    await expectLater(
      database.customStatement(
        '''
        INSERT INTO audio_file_locations (
          location_id, audio_file_id, location_uri,
          normalized_uri, is_current, valid_from
        )
        VALUES (?, ?, ?, ?, ?, ?)
        ''',
        ['location-2', 'audio-1', '/music/a.mp3', '/music/a.mp3', 1, 1000],
      ),
      throwsA(anything),
    );
  });

  test('Incomplete fingerprint is rejected', () async {
    await expectLater(
      database.customStatement(
        '''
        INSERT INTO audio_files (
          audio_file_id, fingerprint_value, created_at, updated_at
        )
        VALUES (?, ?, ?, ?)
        ''',
        ['audio-1', 'fingerprint-value', 1000, 1000],
      ),
      throwsA(anything),
    );
  });

  test('Source cannot link a location belonging to another Audio File',
      () async {
    await insertSource();
    await insertAudioFile(audioFileId: 'audio-1');
    await insertAudioFile(audioFileId: 'audio-2');

    await database.customStatement(
      '''
      INSERT INTO audio_file_locations (
        location_id, audio_file_id, location_uri,
        normalized_uri, is_current, valid_from
      )
      VALUES (?, ?, ?, ?, ?, ?)
      ''',
      ['location-1', 'audio-1', '/music/a.mp3', '/music/a.mp3', 1, 1000],
    );

    await expectLater(
      database.customStatement(
        '''
        INSERT INTO source_audio_files (
          source_id, audio_file_id, location_id, relative_path,
          first_seen_at, last_seen_at, presence_status
        )
        VALUES (?, ?, ?, ?, ?, ?, ?)
        ''',
        [
          'source-1',
          'audio-2',
          'location-1',
          'a.mp3',
          1000,
          1000,
          'present',
        ],
      ),
      throwsA(anything),
    );
  });

  test('Scan state cannot reference a scan belonging to another source',
      () async {
    await insertSource();

    await database.customStatement(
      '''
      INSERT INTO music_sources (
        source_id, source_uri, normalized_source_uri,
        display_name, source_type, access_status, added_at
      )
      VALUES (?, ?, ?, ?, ?, ?, ?)
      ''',
      [
        'source-2',
        'file:///other',
        'file:///other',
        'Other',
        'folder',
        'available',
        1000,
      ],
    );

    await database.customStatement(
      '''
      INSERT INTO source_scan_runs (
        scan_id, source_id, scan_type, status, updated_at
      )
      VALUES (?, ?, ?, ?, ?)
      ''',
      ['scan-1', 'source-1', 'full', 'completed', 1000],
    );

    await expectLater(
      database.customStatement(
        '''
        INSERT INTO source_scan_state (source_id, last_scan_id)
        VALUES (?, ?)
        ''',
        ['source-2', 'scan-1'],
      ),
      throwsA(anything),
    );
  });

  test('Track metadata cannot reference Audio File of another Track',
      () async {
    await insertTrack('track-1');
    await insertTrack('track-2');
    await insertAudioFile(audioFileId: 'audio-1', trackId: 'track-1');

    await expectLater(
      database.customStatement(
        '''
        INSERT INTO track_metadata (
          track_id, title, title_origin,
          title_source_audio_file_id, updated_at
        )
        VALUES (?, ?, ?, ?, ?)
        ''',
        ['track-2', 'Title', 'embedded', 'audio-1', 1000],
      ),
      throwsA(anything),
    );
  });

  test('User metadata cannot have an embedded Audio File source', () async {
    await insertTrack('track-1');

    await expectLater(
      database.customStatement(
        '''
        INSERT INTO track_metadata (
          track_id, title, title_origin,
          title_source_audio_file_id, updated_at
        )
        VALUES (?, ?, ?, ?, ?)
        ''',
        ['track-1', 'Title', 'user', 'audio-some-file', 1000],
      ),
      throwsA(anything),
    );
  });

  test('Artwork storage paths must be unique', () async {
    await database.customStatement(
      '''
      INSERT INTO artwork_assets (
        artwork_asset_id, storage_path, mime_type, created_at
      )
      VALUES (?, ?, ?, ?)
      ''',
      ['artwork-1', 'artwork/cover.jpg', 'image/jpeg', 1000],
    );

    await expectLater(
      database.customStatement(
        '''
        INSERT INTO artwork_assets (
          artwork_asset_id, storage_path, mime_type, created_at
        )
        VALUES (?, ?, ?, ?)
        ''',
        ['artwork-2', 'artwork/cover.jpg', 'image/jpeg', 1000],
      ),
      throwsA(anything),
    );
  });

  test('Artists with identical normalized names are allowed', () async {
    await database.customStatement(
      '''
      INSERT INTO artists (
        artist_id, name, normalized_name, created_at, updated_at
      )
      VALUES (?, ?, ?, ?, ?)
      ''',
      ['artist-1', 'Artist', 'artist', 1000, 1000],
    );

    await database.customStatement(
      '''
      INSERT INTO artists (
        artist_id, name, normalized_name, created_at, updated_at
      )
      VALUES (?, ?, ?, ?, ?)
      ''',
      ['artist-2', 'Artist', 'artist', 1000, 1000],
    );

    final result = await database.customSelect(
      'SELECT COUNT(*) AS count FROM artists',
    ).get();

    expect(result.single.read<int>('count'), 2);
  });

  test('Track artist relation requires an existing Track and Artist',
      () async {
    await insertTrack('track-1');
    await insertArtist('artist-1');

    await database.customStatement(
      '''
      INSERT INTO track_artists (
        track_id, artist_id, role, position, origin
      )
      VALUES (?, ?, ?, ?, ?)
      ''',
      ['track-1', 'artist-1', 'primary', 0, 'user'],
    );

    final result = await database.customSelect(
      'SELECT COUNT(*) AS count FROM track_artists',
    ).get();

    expect(result.single.read<int>('count'), 1);

    await expectLater(
      database.customStatement(
        '''
        INSERT INTO track_artists (
          track_id, artist_id, role, position, origin
        )
        VALUES (?, ?, ?, ?, ?)
        ''',
        ['missing-track', 'artist-1', 'primary', 0, 'user'],
      ),
      throwsA(anything),
    );
  });

  test('Album titles are not globally unique', () async {
    await insertAlbum('album-1');
    await insertAlbum('album-2');

    final result = await database.customSelect(
      'SELECT COUNT(*) AS count FROM albums',
    ).get();

    expect(result.single.read<int>('count'), 2);
  });

  test('Track can occur more than once in the same album', () async {
    await insertTrack('track-1');
    await insertAlbum('album-1');

    await database.customStatement(
      '''
      INSERT INTO track_albums (
        track_album_id, track_id, album_id,
        disc_number, track_number, origin
      )
      VALUES (?, ?, ?, ?, ?, ?)
      ''',
      ['track-album-1', 'track-1', 'album-1', 1, 1, 'user'],
    );

    await database.customStatement(
      '''
      INSERT INTO track_albums (
        track_album_id, track_id, album_id,
        disc_number, track_number, origin
      )
      VALUES (?, ?, ?, ?, ?, ?)
      ''',
      ['track-album-2', 'track-1', 'album-1', 1, 2, 'user'],
    );

    final result = await database.customSelect(
      'SELECT COUNT(*) AS count FROM track_albums',
    ).get();

    expect(result.single.read<int>('count'), 2);
  });

  test('Two album tracks cannot occupy the same position', () async {
    await insertTrack('track-1');
    await insertTrack('track-2');
    await insertAlbum('album-1');

    await database.customStatement(
      '''
      INSERT INTO track_albums (
        track_album_id, track_id, album_id,
        disc_number, track_number, origin
      )
      VALUES (?, ?, ?, ?, ?, ?)
      ''',
      ['track-album-1', 'track-1', 'album-1', 1, 1, 'user'],
    );

    await expectLater(
      database.customStatement(
        '''
        INSERT INTO track_albums (
          track_album_id, track_id, album_id,
          disc_number, track_number, origin
        )
        VALUES (?, ?, ?, ?, ?, ?)
        ''',
        ['track-album-2', 'track-2', 'album-1', 1, 1, 'user'],
      ),
      throwsA(anything),
    );
  });

  test('Playlist can contain the same Track more than once', () async {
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

    await database.customStatement(
      '''
      INSERT INTO playlist_items (
        playlist_item_id, playlist_id, track_id, position, added_at
      )
      VALUES (?, ?, ?, ?, ?)
      ''',
      ['item-2', 'playlist-1', 'track-1', 1, 1000],
    );

    final result = await database.customSelect(
      'SELECT COUNT(*) AS count FROM playlist_items',
    ).get();

    expect(result.single.read<int>('count'), 2);
  });

  test('Playlist item positions must be unique within a Playlist', () async {
    await insertTrack('track-1');
    await insertTrack('track-2');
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
      database.customStatement(
        '''
        INSERT INTO playlist_items (
          playlist_item_id, playlist_id, track_id, position, added_at
        )
        VALUES (?, ?, ?, ?, ?)
        ''',
        ['item-2', 'playlist-1', 'track-2', 0, 1000],
      ),
      throwsA(anything),
    );
  });

  test('Track can have multiple user tags', () async {
    await insertTrack('track-1');
    await insertTag('tag-1');
    await insertTag('tag-2');

    await database.customStatement(
      '''
      INSERT INTO track_tags (track_id, tag_id, assigned_at)
      VALUES (?, ?, ?)
      ''',
      ['track-1', 'tag-1', 1000],
    );

    await database.customStatement(
      '''
      INSERT INTO track_tags (track_id, tag_id, assigned_at)
      VALUES (?, ?, ?)
      ''',
      ['track-1', 'tag-2', 1000],
    );

    final result = await database.customSelect(
      'SELECT COUNT(*) AS count FROM track_tags WHERE track_id = ?',
      variables: [
        Variable.withString('track-1'),
      ],
    ).get();

    expect(result.single.read<int>('count'), 2);
  });

  test('A tag cannot be assigned twice to the same Track', () async {
    await insertTrack('track-1');
    await insertTag('tag-1');

    await database.customStatement(
      '''
      INSERT INTO track_tags (track_id, tag_id, assigned_at)
      VALUES (?, ?, ?)
      ''',
      ['track-1', 'tag-1', 1000],
    );

    await expectLater(
      database.customStatement(
        '''
        INSERT INTO track_tags (track_id, tag_id, assigned_at)
        VALUES (?, ?, ?)
        ''',
        ['track-1', 'tag-1', 2000],
      ),
      throwsA(anything),
    );
  });
}
