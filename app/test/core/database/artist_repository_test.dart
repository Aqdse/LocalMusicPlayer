import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/artist_repository.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/repositories/drift_artist_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late ArtistRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_artist_repository_test_',
    );

    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );

    repository = DriftArtistRepository(database.artistsDao);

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
    String name = 'Artist',
    String normalizedName = 'artist',
    int createdAt = 1000,
    int updatedAt = 1000,
  }) {
    return repository.createArtist(
      artistId: artistId,
      name: name,
      normalizedName: normalizedName,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  test('creates and retrieves an Artist', () async {
    await createArtist();

    final artist = await repository.getById('artist-1');

    expect(artist, isNotNull);
    expect(artist!.artistId, 'artist-1');
    expect(artist.name, 'Artist');
    expect(artist.normalizedName, 'artist');
    expect(artist.createdAt, 1000);
    expect(artist.updatedAt, 1000);
  });

  test('returns null when Artist does not exist', () async {
    expect(await repository.getById('missing'), isNull);
  });

  test('returns an empty list for empty IDs', () async {
    await createArtist();

    expect(await repository.getByIds([]), isEmpty);
  });

  test('retrieves Artists by IDs in deterministic order', () async {
    await createArtist(artistId: 'artist-b', createdAt: 2000);
    await createArtist(artistId: 'artist-a', createdAt: 1000);

    final artists = await repository.getByIds(['artist-b', 'artist-a']);

    expect(artists.map((artist) => artist.artistId).toList(), [
      'artist-a',
      'artist-b',
    ]);
  });

  test('allows duplicate normalized names', () async {
    await createArtist(artistId: 'artist-1');
    await createArtist(
      artistId: 'artist-2',
      name: 'ARTIST',
      normalizedName: 'artist',
    );

    final artists = await repository.getByNormalizedName('artist');

    expect(artists, hasLength(2));
  });

  test('returns all Artists in deterministic order', () async {
    await createArtist(
      artistId: 'artist-b',
      name: 'Beta',
      normalizedName: 'beta',
    );
    await createArtist(
      artistId: 'artist-a',
      name: 'Alpha',
      normalizedName: 'alpha',
    );

    final artists = await repository.getAll();

    expect(artists.map((artist) => artist.artistId).toList(), [
      'artist-a',
      'artist-b',
    ]);
  });

  test('updates Artist fields', () async {
    await createArtist();

    final updated = await repository.updateArtist(
      artistId: 'artist-1',
      name: 'Updated Artist',
      normalizedName: 'updated artist',
      updatedAt: 2000,
    );

    expect(updated, isTrue);

    final artist = await repository.getById('artist-1');

    expect(artist!.name, 'Updated Artist');
    expect(artist.normalizedName, 'updated artist');
    expect(artist.createdAt, 1000);
    expect(artist.updatedAt, 2000);
  });

  test('returns false when updating a missing Artist', () async {
    final updated = await repository.updateArtist(
      artistId: 'missing',
      name: 'Artist',
      normalizedName: 'artist',
      updatedAt: 2000,
    );

    expect(updated, isFalse);
  });

  test('deletes an Artist', () async {
    await createArtist();

    expect(await repository.deleteArtist('artist-1'), isTrue);
    expect(await repository.getById('artist-1'), isNull);
  });

  test('returns false when deleting a missing Artist', () async {
    expect(await repository.deleteArtist('missing'), isFalse);
  });

  test('counts Artists', () async {
    await createArtist();
    await createArtist(artistId: 'artist-2');

    expect(await repository.countAll(), 2);
  });
}
