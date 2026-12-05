import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/repositories/drift_track_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late DriftTrackRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'track_relationship_repository_test_',
    );

    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );

    await database.customSelect('SELECT 1').get();

    repository = DriftTrackRepository(database.tracksDao);
  });

  tearDown(() async {
    await database.close();
    await tempDirectory.delete(recursive: true);
  });

  Future<void> insertTrack(String trackId) async {
    await database.customStatement(
      '''
      INSERT INTO tracks (
        track_id,
        created_at,
        updated_at,
        record_status
      )
      VALUES (?, 1, 1, 'active')
      ''',
      [trackId],
    );
  }

  Future<void> insertAudioFile({
    required String audioFileId,
    required String trackId,
  }) async {
    await database.customStatement(
      '''
      INSERT INTO audio_files (
        audio_file_id,
        track_id,
        created_at,
        updated_at
      )
      VALUES (?, ?, 1, 1)
      ''',
      [audioFileId, trackId],
    );
  }

  Future<void> insertArtist({
    required String artistId,
    required String name,
  }) async {
    await database.customStatement(
      '''
      INSERT INTO artists (
        artist_id,
        name,
        normalized_name,
        created_at,
        updated_at
      )
      VALUES (?, ?, ?, 1, 1)
      ''',
      [artistId, name, name.toLowerCase()],
    );
  }

  Future<void> insertAlbum({
    required String albumId,
    required String title,
  }) async {
    await database.customStatement(
      '''
      INSERT INTO albums (
        album_id,
        title,
        normalized_title,
        created_at,
        updated_at
      )
      VALUES (?, ?, ?, 1, 1)
      ''',
      [albumId, title, title.toLowerCase()],
    );
  }

  group('TrackRepository TrackвЂ“Artist relations', () {
    test('returns an empty list when Track has no Artists', () async {
      await insertTrack('track-1');

      final artists = await repository.getArtistsForTrack('track-1');

      expect(artists, isEmpty);
    });

    test(
      'returns Artists in position order and preserves relation data',
      () async {
        await insertTrack('track-1');
        await insertAudioFile(audioFileId: 'audio-1', trackId: 'track-1');

        await insertArtist(artistId: 'artist-a', name: 'Artist A');
        await insertArtist(artistId: 'artist-b', name: 'Artist B');
        await insertArtist(artistId: 'artist-c', name: 'Artist C');

        await database.customStatement('''
        INSERT INTO track_artists (
          track_id,
          artist_id,
          role,
          position,
          origin,
          source_audio_file_id
        )
        VALUES
          ('track-1', 'artist-b', 'featured', 2, 'user', NULL),
          ('track-1', 'artist-c', 'composer', 0, 'user', NULL),
          ('track-1', 'artist-a', 'main', 0, 'embedded', 'audio-1')
        ''');

        final artists = await repository.getArtistsForTrack('track-1');

        expect(artists.map((artist) => artist.artistId).toList(), [
          'artist-a',
          'artist-c',
          'artist-b',
        ]);

        expect(artists.map((artist) => artist.role).toList(), [
          'main',
          'composer',
          'featured',
        ]);

        expect(artists.map((artist) => artist.position).toList(), [0, 0, 2]);

        expect(artists[0].trackId, 'track-1');
        expect(artists[0].origin, 'embedded');
        expect(artists[0].sourceAudioFileId, 'audio-1');

        expect(artists[1].origin, 'user');
        expect(artists[1].sourceAudioFileId, isNull);

        expect(artists[2].origin, 'user');
        expect(artists[2].sourceAudioFileId, isNull);
      },
    );
  });

  group('TrackRepository TrackвЂ“Album relations', () {
    test('returns an empty list when Track has no Albums', () async {
      await insertTrack('track-1');

      final albums = await repository.getAlbumsForTrack('track-1');

      expect(albums, isEmpty);
    });

    test('returns all Album occurrences in disc and track order', () async {
      await insertTrack('track-1');

      await insertAlbum(albumId: 'album-a', title: 'Album A');
      await insertAlbum(albumId: 'album-b', title: 'Album B');
      await insertAlbum(albumId: 'album-c', title: 'Album C');

      await database.customStatement('''
        INSERT INTO track_albums (
          track_album_id,
          track_id,
          album_id,
          disc_number,
          track_number,
          origin,
          source_audio_file_id
        )
        VALUES
          ('occurrence-c', 'track-1', 'album-c', NULL, NULL, 'user', NULL),
          ('occurrence-a', 'track-1', 'album-a', 2, 1, 'user', NULL),
          ('occurrence-b', 'track-1', 'album-b', 1, 10, 'user', NULL)
        ''');

      final albums = await repository.getAlbumsForTrack('track-1');

      expect(albums.map((album) => album.trackAlbumId).toList(), [
        'occurrence-c',
        'occurrence-b',
        'occurrence-a',
      ]);

      expect(albums.map((album) => album.albumId).toList(), [
        'album-c',
        'album-b',
        'album-a',
      ]);

      expect(albums.map((album) => album.discNumber).toList(), [null, 1, 2]);

      expect(albums.map((album) => album.trackNumber).toList(), [null, 10, 1]);

      expect(albums.every((album) => album.trackId == 'track-1'), isTrue);
      expect(albums.every((album) => album.origin == 'user'), isTrue);
      expect(albums.every((album) => album.sourceAudioFileId == null), isTrue);
    });
  });
}
