import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/album_repository.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/repositories/drift_album_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late AlbumRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_album_repository_test_',
    );

    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );

    repository = DriftAlbumRepository(database.albumsDao);

    await database.customSelect('SELECT 1').get();
  });

  tearDown(() async {
    await database.close();

    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<void> createArtist({String artistId = 'artist-1'}) {
    return database.artistsDao.createArtist(
      artistId: artistId,
      name: 'Artist',
      normalizedName: 'artist',
      createdAt: 1000,
      updatedAt: 1000,
    );
  }

  Future<void> createAlbum({
    String albumId = 'album-1',
    String title = 'Album',
    String normalizedTitle = 'album',
    int? releaseYear = 2020,
    String? releaseDate = '2020-01-01',
    String? albumType = 'studio',
    String? edition = 'standard',
    String? label = 'Label',
    String? catalogNumber = 'CAT-001',
    int createdAt = 1000,
    int updatedAt = 1000,
  }) {
    return repository.createAlbum(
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

  test('returns null when Album does not exist', () async {
    expect(await repository.getById('missing'), isNull);
  });

  test('returns Albums matching the supplied IDs', () async {
    await createAlbum(
      albumId: 'album-2',
      title: 'Second Album',
      normalizedTitle: 'second album',
    );
    await createAlbum(
      albumId: 'album-1',
      title: 'First Album',
      normalizedTitle: 'first album',
    );
    await createAlbum(
      albumId: 'album-3',
      title: 'Unrequested Album',
      normalizedTitle: 'unrequested album',
    );

    final albums = await repository.getByIds(['album-2', 'album-1']);

    expect(albums.map((album) => album.albumId).toSet(), {
      'album-1',
      'album-2',
    });
    expect(albums, hasLength(2));
    expect(albums.first.albumId, 'album-1');
  });

  test('returns an empty list when no Album IDs are supplied', () async {
    await createAlbum();

    final albums = await repository.getByIds([]);

    expect(albums, isEmpty);
  });

  test('allows duplicate normalized titles', () async {
    await createAlbum(albumId: 'album-1');
    await createAlbum(albumId: 'album-2', title: 'ALBUM');

    final albums = await repository.getByNormalizedTitle('album');

    expect(albums, hasLength(2));
  });

  test('returns Albums in deterministic order', () async {
    await createAlbum(
      albumId: 'album-b',
      title: 'Beta',
      normalizedTitle: 'beta',
    );
    await createAlbum(
      albumId: 'album-a',
      title: 'Alpha',
      normalizedTitle: 'alpha',
    );

    final albums = await repository.getAll();

    expect(albums.map((album) => album.albumId).toList(), [
      'album-a',
      'album-b',
    ]);
  });

  test('updates Album fields and clears nullable fields', () async {
    await createAlbum();

    final updated = await repository.updateAlbum(
      albumId: 'album-1',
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

    expect(updated, isTrue);

    final album = await repository.getById('album-1');

    expect(album, isNotNull);
    expect(album!.title, 'Updated Album');
    expect(album.normalizedTitle, 'updated album');
    expect(album.releaseYear, isNull);
    expect(album.releaseDate, isNull);
    expect(album.albumType, isNull);
    expect(album.edition, isNull);
    expect(album.label, isNull);
    expect(album.catalogNumber, isNull);
    expect(album.createdAt, 1000);
    expect(album.updatedAt, 2000);
  });

  test('returns false when updating a missing Album', () async {
    final updated = await repository.updateAlbum(
      albumId: 'missing',
      title: 'Album',
      normalizedTitle: 'album',
      releaseYear: null,
      releaseDate: null,
      albumType: null,
      edition: null,
      label: null,
      catalogNumber: null,
      updatedAt: 2000,
    );

    expect(updated, isFalse);
  });

  test('adds and retrieves Album Artist relationships', () async {
    await createArtist();
    await createAlbum();

    await repository.addAlbumArtist(
      albumId: 'album-1',
      artistId: 'artist-1',
      role: 'primary',
      position: 0,
    );

    final links = await repository.getArtistsForAlbum('album-1');

    expect(links, hasLength(1));
    expect(links.single.albumId, 'album-1');
    expect(links.single.artistId, 'artist-1');
    expect(links.single.role, 'primary');
    expect(links.single.position, 0);
  });

  test('allows the same Artist to have multiple roles on an Album', () async {
    await createArtist();
    await createAlbum();

    await repository.addAlbumArtist(
      albumId: 'album-1',
      artistId: 'artist-1',
      role: 'primary',
    );

    await repository.addAlbumArtist(
      albumId: 'album-1',
      artistId: 'artist-1',
      role: 'producer',
    );

    final links = await repository.getArtistsForAlbum('album-1');

    expect(links, hasLength(2));
    expect(links.map((link) => link.role).toSet(), {'primary', 'producer'});
  });

  test('orders Album Artist relationships by position', () async {
    await createArtist(artistId: 'artist-1');
    await createArtist(artistId: 'artist-2');
    await createAlbum();

    await repository.addAlbumArtist(
      albumId: 'album-1',
      artistId: 'artist-2',
      role: 'primary',
      position: 2,
    );

    await repository.addAlbumArtist(
      albumId: 'album-1',
      artistId: 'artist-1',
      role: 'primary',
      position: 1,
    );

    final links = await repository.getArtistsForAlbum('album-1');

    expect(links.map((link) => link.artistId).toList(), [
      'artist-1',
      'artist-2',
    ]);
  });

  test('updates Album Artist position', () async {
    await createArtist();
    await createAlbum();

    await repository.addAlbumArtist(
      albumId: 'album-1',
      artistId: 'artist-1',
      role: 'primary',
    );

    final updated = await repository.updateAlbumArtistPosition(
      albumId: 'album-1',
      artistId: 'artist-1',
      role: 'primary',
      position: 5,
    );

    expect(updated, isTrue);

    final links = await repository.getArtistsForAlbum('album-1');

    expect(links.single.position, 5);
  });

  test('returns false when updating a missing relationship', () async {
    final updated = await repository.updateAlbumArtistPosition(
      albumId: 'missing',
      artistId: 'missing',
      role: 'primary',
      position: 1,
    );

    expect(updated, isFalse);
  });

  test('removes an Album Artist relationship', () async {
    await createArtist();
    await createAlbum();

    await repository.addAlbumArtist(
      albumId: 'album-1',
      artistId: 'artist-1',
      role: 'primary',
    );

    expect(
      await repository.removeAlbumArtist(
        albumId: 'album-1',
        artistId: 'artist-1',
        role: 'primary',
      ),
      isTrue,
    );

    expect(await repository.getArtistsForAlbum('album-1'), isEmpty);
  });

  test('returns false when removing a missing relationship', () async {
    expect(
      await repository.removeAlbumArtist(
        albumId: 'missing',
        artistId: 'missing',
        role: 'primary',
      ),
      isFalse,
    );
  });

  test('deleting an Album cascades its Artist relationships', () async {
    await createArtist();
    await createAlbum();

    await repository.addAlbumArtist(
      albumId: 'album-1',
      artistId: 'artist-1',
      role: 'primary',
    );

    expect(await repository.deleteAlbum('album-1'), isTrue);
    expect(await repository.getArtistsForAlbum('album-1'), isEmpty);
  });

  test('returns false when deleting a missing Album', () async {
    expect(await repository.deleteAlbum('missing'), isFalse);
  });

  test('counts Albums', () async {
    await createAlbum();
    await createAlbum(albumId: 'album-2');

    expect(await repository.countAll(), 2);
  });

  test('rejects a relationship with a missing Artist', () async {
    await createAlbum();

    await expectLater(
      repository.addAlbumArtist(
        albumId: 'album-1',
        artistId: 'missing',
        role: 'primary',
      ),
      throwsA(anything),
    );
  });

  test('prevents deleting an Artist referenced by an Album', () async {
    await createArtist();
    await createAlbum();

    await repository.addAlbumArtist(
      albumId: 'album-1',
      artistId: 'artist-1',
      role: 'primary',
    );

    await expectLater(
      database.artistsDao.deleteArtist('artist-1'),
      throwsA(anything),
    );
  });
}
