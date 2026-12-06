import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_albums_dao_test_',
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

  Future<void> createAlbum({
    String albumId = 'album-1',
    String title = 'Test Album',
    String normalizedTitle = 'test album',
    int? releaseYear,
    String? releaseDate,
    String? albumType,
    String? edition,
    String? label,
    String? catalogNumber,
    int createdAt = 1000,
    int updatedAt = 1000,
  }) {
    return database.albumsDao.createAlbum(
      albumId: albumId,
      title: title,
      normalizedTitle: normalizedTitle,
      releaseYear: releaseYear,
      releaseDate: releaseDate,
      albumType: albumType,
      edition: edition,
      label: label,
      catalogNumber: catalogNumber,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Future<void> createArtist({
    String artistId = 'artist-1',
    String name = 'Test Artist',
    String normalizedName = 'test artist',
  }) {
    return database.artistsDao.createArtist(
      artistId: artistId,
      name: name,
      normalizedName: normalizedName,
      createdAt: 1000,
      updatedAt: 1000,
    );
  }

  Future<void> createTrack({String trackId = 'track-1'}) {
    return database.tracksDao.createTrack(trackId: trackId, createdAt: 1000);
  }

  Future<void> linkTrackToAlbum({
    String trackId = 'track-1',
    String albumId = 'album-1',
  }) {
    return database.customStatement(
      '''
      INSERT INTO track_albums (
        track_album_id,
        track_id,
        album_id,
        origin
      )
      VALUES (?, ?, ?, ?)
      ''',
      ['track-album-1', trackId, albumId, 'user'],
    );
  }

  Future<void> linkArtistToAlbum({
    String albumId = 'album-1',
    String artistId = 'artist-1',
    String role = 'primary',
    int position = 0,
  }) {
    return database.albumsDao.addAlbumArtist(
      albumId: albumId,
      artistId: artistId,
      role: role,
      position: position,
    );
  }

  test('creates and retrieves an Album with nullable fields', () async {
    await createAlbum(
      releaseYear: 2020,
      releaseDate: '2020-05-15',
      albumType: 'album',
      edition: 'Deluxe',
      label: 'Test Label',
      catalogNumber: 'CAT-001',
    );

    final album = await database.albumsDao.getById('album-1');

    expect(album, isNotNull);
    expect(album!.albumId, 'album-1');
    expect(album.title, 'Test Album');
    expect(album.normalizedTitle, 'test album');
    expect(album.releaseYear, 2020);
    expect(album.releaseDate, '2020-05-15');
    expect(album.albumType, 'album');
    expect(album.edition, 'Deluxe');
    expect(album.label, 'Test Label');
    expect(album.catalogNumber, 'CAT-001');
    expect(album.createdAt, 1000);
    expect(album.updatedAt, 1000);
  });

  test('creates an Album with optional fields set to null', () async {
    await createAlbum();

    final album = await database.albumsDao.getById('album-1');

    expect(album, isNotNull);
    expect(album!.releaseYear, isNull);
    expect(album.releaseDate, isNull);
    expect(album.albumType, isNull);
    expect(album.edition, isNull);
    expect(album.label, isNull);
    expect(album.catalogNumber, isNull);
  });

  test('returns null when Album does not exist', () async {
    final album = await database.albumsDao.getById('missing-album');

    expect(album, isNull);
  });

  test(
    'returns Albums matching the supplied IDs in deterministic order',
    () async {
      await createAlbum(
        albumId: 'album-3',
        title: 'Beta',
        normalizedTitle: 'beta',
      );

      await createAlbum(
        albumId: 'album-2',
        title: 'Alpha B',
        normalizedTitle: 'alpha',
      );

      await createAlbum(
        albumId: 'album-1',
        title: 'Alpha A',
        normalizedTitle: 'alpha',
      );

      await createAlbum(
        albumId: 'album-4',
        title: 'Unrequested',
        normalizedTitle: 'unrequested',
      );

      final albums = await database.albumsDao.getByIds([
        'album-3',
        'album-2',
        'album-1',
      ]);

      expect(albums.map((album) => album.albumId).toList(), [
        'album-1',
        'album-2',
        'album-3',
      ]);
    },
  );

  test('returns an empty list when no Album IDs are supplied', () async {
    await createAlbum();

    final albums = await database.albumsDao.getByIds([]);

    expect(albums, isEmpty);
  });

  test('allows Albums with identical normalized titles', () async {
    await createAlbum(
      albumId: 'album-1',
      title: 'Greatest Hits',
      normalizedTitle: 'greatest hits',
    );

    await createAlbum(
      albumId: 'album-2',
      title: 'Greatest Hits (Deluxe)',
      normalizedTitle: 'greatest hits',
    );

    final albums = await database.albumsDao.getByNormalizedTitle(
      'greatest hits',
    );

    expect(albums.length, 2);
    expect(albums.map((album) => album.albumId).toList(), [
      'album-1',
      'album-2',
    ]);
  });

  test('searches by exact normalized title', () async {
    await createAlbum(albumId: 'album-1', normalizedTitle: 'the album');

    await createAlbum(albumId: 'album-2', normalizedTitle: 'another album');

    final albums = await database.albumsDao.getByNormalizedTitle('the album');

    expect(albums.length, 1);
    expect(albums.single.albumId, 'album-1');
  });

  test('returns Albums in deterministic order', () async {
    await createAlbum(
      albumId: 'album-3',
      title: 'Beta',
      normalizedTitle: 'beta',
    );

    await createAlbum(
      albumId: 'album-2',
      title: 'Alpha B',
      normalizedTitle: 'alpha',
    );

    await createAlbum(
      albumId: 'album-1',
      title: 'Alpha A',
      normalizedTitle: 'alpha',
    );

    final albums = await database.albumsDao.getAll();

    expect(albums.map((album) => album.albumId).toList(), [
      'album-1',
      'album-2',
      'album-3',
    ]);
  });

  test('updates Album fields and timestamp', () async {
    await createAlbum(
      releaseYear: 2000,
      albumType: 'album',
      edition: 'Original',
    );

    final updatedCount = await database.albumsDao.updateAlbum(
      albumId: 'album-1',
      title: 'Updated Album',
      normalizedTitle: 'updated album',
      releaseYear: 2024,
      releaseDate: '2024-01-10',
      albumType: 'EP',
      edition: 'Remastered',
      label: 'New Label',
      catalogNumber: 'NEW-001',
      updatedAt: 2000,
    );

    expect(updatedCount, 1);

    final album = await database.albumsDao.getById('album-1');

    expect(album, isNotNull);
    expect(album!.title, 'Updated Album');
    expect(album.normalizedTitle, 'updated album');
    expect(album.releaseYear, 2024);
    expect(album.releaseDate, '2024-01-10');
    expect(album.albumType, 'EP');
    expect(album.edition, 'Remastered');
    expect(album.label, 'New Label');
    expect(album.catalogNumber, 'NEW-001');
    expect(album.createdAt, 1000);
    expect(album.updatedAt, 2000);
  });

  test('update can clear nullable Album fields', () async {
    await createAlbum(
      releaseYear: 2020,
      releaseDate: '2020-01-01',
      albumType: 'album',
      edition: 'Deluxe',
      label: 'Label',
      catalogNumber: 'CAT-1',
    );

    await database.albumsDao.updateAlbum(
      albumId: 'album-1',
      title: 'Test Album',
      normalizedTitle: 'test album',
      releaseYear: null,
      releaseDate: null,
      albumType: null,
      edition: null,
      label: null,
      catalogNumber: null,
      updatedAt: 2000,
    );

    final album = await database.albumsDao.getById('album-1');

    expect(album, isNotNull);
    expect(album!.releaseYear, isNull);
    expect(album.releaseDate, isNull);
    expect(album.albumType, isNull);
    expect(album.edition, isNull);
    expect(album.label, isNull);
    expect(album.catalogNumber, isNull);
  });

  test('updating a missing Album returns zero', () async {
    final updatedCount = await database.albumsDao.updateAlbum(
      albumId: 'missing-album',
      title: 'Updated Album',
      normalizedTitle: 'updated album',
      releaseYear: null,
      releaseDate: null,
      albumType: null,
      edition: null,
      label: null,
      catalogNumber: null,
      updatedAt: 2000,
    );

    expect(updatedCount, 0);
  });

  test('rejects a non-positive release year', () async {
    await expectLater(createAlbum(releaseYear: 0), throwsA(anything));
  });

  test('adds and retrieves Album Artist relationships in order', () async {
    await createAlbum();
    await createArtist(artistId: 'artist-1');
    await createArtist(
      artistId: 'artist-2',
      name: 'Second Artist',
      normalizedName: 'second artist',
    );

    await linkArtistToAlbum(artistId: 'artist-2', position: 2);
    await linkArtistToAlbum(artistId: 'artist-1', position: 1);

    final artists = await database.albumsDao.getArtistsForAlbum('album-1');

    expect(artists.map((link) => link.artistId).toList(), [
      'artist-1',
      'artist-2',
    ]);
    expect(artists.map((link) => link.position).toList(), [1, 2]);
  });

  test('allows the same Artist to have different roles on an Album', () async {
    await createAlbum();
    await createArtist();

    await linkArtistToAlbum(role: 'primary');
    await linkArtistToAlbum(role: 'producer');

    final artists = await database.albumsDao.getArtistsForAlbum('album-1');

    expect(artists.length, 2);
    expect(artists.map((link) => link.role).toSet(), {'primary', 'producer'});
  });

  test('updates Album Artist position', () async {
    await createAlbum();
    await createArtist();
    await linkArtistToAlbum(position: 0);

    final updatedCount = await database.albumsDao.updateAlbumArtistPosition(
      albumId: 'album-1',
      artistId: 'artist-1',
      role: 'primary',
      position: 5,
    );

    expect(updatedCount, 1);

    final artists = await database.albumsDao.getArtistsForAlbum('album-1');

    expect(artists.single.position, 5);
  });

  test('updating a missing Album Artist relationship returns zero', () async {
    final updatedCount = await database.albumsDao.updateAlbumArtistPosition(
      albumId: 'album-1',
      artistId: 'artist-1',
      role: 'primary',
      position: 1,
    );

    expect(updatedCount, 0);
  });

  test('rejects a negative Album Artist position', () async {
    await createAlbum();
    await createArtist();

    await expectLater(linkArtistToAlbum(position: -1), throwsA(anything));
  });

  test('removes an Album Artist relationship', () async {
    await createAlbum();
    await createArtist();
    await linkArtistToAlbum();

    final removedCount = await database.albumsDao.removeAlbumArtist(
      albumId: 'album-1',
      artistId: 'artist-1',
      role: 'primary',
    );

    expect(removedCount, 1);
    expect(await database.albumsDao.getArtistsForAlbum('album-1'), isEmpty);
  });

  test('removing a missing Album Artist relationship returns zero', () async {
    final removedCount = await database.albumsDao.removeAlbumArtist(
      albumId: 'album-1',
      artistId: 'artist-1',
      role: 'primary',
    );

    expect(removedCount, 0);
  });

  test('deletes an Album and cascades its Artist relationships', () async {
    await createAlbum();
    await createArtist();
    await linkArtistToAlbum();

    final deletedCount = await database.albumsDao.deleteAlbum('album-1');

    expect(deletedCount, 1);
    expect(await database.albumsDao.getById('album-1'), isNull);
    expect(await database.albumsDao.getArtistsForAlbum('album-1'), isEmpty);

    // The Artist itself is not deleted.
    expect(await database.artistsDao.getById('artist-1'), isNotNull);
  });

  test('deleting an Album referenced by a Track is rejected', () async {
    await createAlbum();
    await createTrack();
    await linkTrackToAlbum();

    await expectLater(
      database.albumsDao.deleteAlbum('album-1'),
      throwsA(anything),
    );

    expect(await database.albumsDao.getById('album-1'), isNotNull);
  });

  test('deleting a missing Album returns zero', () async {
    final deletedCount = await database.albumsDao.deleteAlbum('missing-album');

    expect(deletedCount, 0);
  });

  test('counts all Albums', () async {
    expect(await database.albumsDao.countAll(), 0);

    await createAlbum(albumId: 'album-1');
    await createAlbum(albumId: 'album-2');
    await createAlbum(albumId: 'album-3');

    expect(await database.albumsDao.countAll(), 3);
  });
}
