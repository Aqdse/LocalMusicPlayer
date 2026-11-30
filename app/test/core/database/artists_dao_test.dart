import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_artists_dao_test_',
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

  Future<void> createArtist({
    String artistId = 'artist-1',
    String name = 'Test Artist',
    String normalizedName = 'test artist',
    int createdAt = 1000,
    int updatedAt = 1000,
  }) {
    return database.artistsDao.createArtist(
      artistId: artistId,
      name: name,
      normalizedName: normalizedName,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Future<void> createTrack({String trackId = 'track-1'}) {
    return database.tracksDao.createTrack(trackId: trackId, createdAt: 1000);
  }

  Future<void> createAlbum({String albumId = 'album-1'}) {
    return database.customStatement(
      '''
      INSERT INTO albums (
        album_id, title, normalized_title, created_at, updated_at
      )
      VALUES (?, ?, ?, ?, ?)
      ''',
      [albumId, 'Test Album', 'test album', 1000, 1000],
    );
  }

  Future<void> linkArtistToTrack({
    String trackId = 'track-1',
    String artistId = 'artist-1',
  }) {
    return database.customStatement(
      '''
      INSERT INTO track_artists (
        track_id, artist_id, role, position, origin
      )
      VALUES (?, ?, ?, ?, ?)
      ''',
      [trackId, artistId, 'primary', 0, 'user'],
    );
  }

  Future<void> linkArtistToAlbum({
    String albumId = 'album-1',
    String artistId = 'artist-1',
  }) {
    return database.customStatement(
      '''
      INSERT INTO album_artists (
        album_id, artist_id, role, position
      )
      VALUES (?, ?, ?, ?)
      ''',
      [albumId, artistId, 'primary', 0],
    );
  }

  test('creates and retrieves an Artist', () async {
    await createArtist();

    final artist = await database.artistsDao.getById('artist-1');

    expect(artist, isNotNull);
    expect(artist!.artistId, 'artist-1');
    expect(artist.name, 'Test Artist');
    expect(artist.normalizedName, 'test artist');
    expect(artist.createdAt, 1000);
    expect(artist.updatedAt, 1000);
  });

  test('returns null when Artist does not exist', () async {
    final artist = await database.artistsDao.getById('missing-artist');

    expect(artist, isNull);
  });

  test('returns Artists matching supplied IDs', () async {
    await createArtist(artistId: 'artist-2', createdAt: 2000);
    await createArtist(artistId: 'artist-1', createdAt: 1000);
    await createArtist(artistId: 'artist-3', createdAt: 3000);

    final artists = await database.artistsDao.getByIds([
      'artist-3',
      'artist-1',
    ]);

    expect(artists.map((artist) => artist.artistId).toList(), [
      'artist-1',
      'artist-3',
    ]);
  });

  test('returns an empty list for an empty ID list', () async {
    await createArtist();

    final artists = await database.artistsDao.getByIds([]);

    expect(artists, isEmpty);
  });

  test('allows Artists with identical normalized names', () async {
    await createArtist(
      artistId: 'artist-1',
      name: 'Artist',
      normalizedName: 'artist',
    );

    await createArtist(
      artistId: 'artist-2',
      name: 'Artist',
      normalizedName: 'artist',
    );

    final artists = await database.artistsDao.getByNormalizedName('artist');

    expect(artists.length, 2);
    expect(artists.map((artist) => artist.artistId).toList(), [
      'artist-1',
      'artist-2',
    ]);
  });

  test('searches by exact normalized name', () async {
    await createArtist(artistId: 'artist-1', normalizedName: 'the artist');

    await createArtist(artistId: 'artist-2', normalizedName: 'another artist');

    final artists = await database.artistsDao.getByNormalizedName('the artist');

    expect(artists.length, 1);
    expect(artists.single.artistId, 'artist-1');
  });

  test('returns all Artists in deterministic order', () async {
    await createArtist(
      artistId: 'artist-3',
      name: 'Beta',
      normalizedName: 'beta',
    );

    await createArtist(
      artistId: 'artist-2',
      name: 'Alpha B',
      normalizedName: 'alpha',
    );

    await createArtist(
      artistId: 'artist-1',
      name: 'Alpha A',
      normalizedName: 'alpha',
    );

    final artists = await database.artistsDao.getAll();

    expect(artists.map((artist) => artist.artistId).toList(), [
      'artist-1',
      'artist-2',
      'artist-3',
    ]);
  });

  test('updates Artist name, normalized name and timestamp', () async {
    await createArtist();

    final updatedCount = await database.artistsDao.updateArtist(
      artistId: 'artist-1',
      name: 'Updated Artist',
      normalizedName: 'updated artist',
      updatedAt: 2000,
    );

    expect(updatedCount, 1);

    final artist = await database.artistsDao.getById('artist-1');

    expect(artist, isNotNull);
    expect(artist!.name, 'Updated Artist');
    expect(artist.normalizedName, 'updated artist');
    expect(artist.updatedAt, 2000);
    expect(artist.createdAt, 1000);
  });

  test('updating a missing Artist returns zero', () async {
    final updatedCount = await database.artistsDao.updateArtist(
      artistId: 'missing-artist',
      name: 'Updated Artist',
      normalizedName: 'updated artist',
      updatedAt: 2000,
    );

    expect(updatedCount, 0);
  });

  test('deletes an unreferenced Artist', () async {
    await createArtist();

    final deletedCount = await database.artistsDao.deleteArtist('artist-1');

    expect(deletedCount, 1);
    expect(await database.artistsDao.getById('artist-1'), isNull);
  });

  test('deleting a missing Artist returns zero', () async {
    final deletedCount = await database.artistsDao.deleteArtist(
      'missing-artist',
    );

    expect(deletedCount, 0);
  });

  test('cannot delete an Artist referenced by a Track', () async {
    await createTrack();
    await createArtist();
    await linkArtistToTrack();

    await expectLater(
      database.artistsDao.deleteArtist('artist-1'),
      throwsA(anything),
    );

    expect(await database.artistsDao.getById('artist-1'), isNotNull);
  });

  test('cannot delete an Artist referenced by an Album', () async {
    await createAlbum();
    await createArtist();
    await linkArtistToAlbum();

    await expectLater(
      database.artistsDao.deleteArtist('artist-1'),
      throwsA(anything),
    );

    expect(await database.artistsDao.getById('artist-1'), isNotNull);
  });

  test('counts all Artists', () async {
    expect(await database.artistsDao.countAll(), 0);

    await createArtist(artistId: 'artist-1');
    await createArtist(artistId: 'artist-2');
    await createArtist(artistId: 'artist-3');

    expect(await database.artistsDao.countAll(), 3);
  });
}
