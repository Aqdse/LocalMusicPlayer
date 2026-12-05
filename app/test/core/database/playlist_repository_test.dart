import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/repositories/drift_playlist_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late DriftPlaylistRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_playlist_repository_test_',
    );

    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );

    await database.customSelect('SELECT 1').get();

    repository = DriftPlaylistRepository(database.playlistsDao);
  });

  tearDown(() async {
    await database.close();

    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<void> createPlaylist({
    String playlistId = 'playlist-1',
    String name = 'Test Playlist',
    String? description,
    int createdAt = 1000,
    int updatedAt = 1000,
  }) {
    return repository.createPlaylist(
      playlistId: playlistId,
      name: name,
      description: description,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Future<void> createTrack(String trackId) {
    return database.tracksDao.createTrack(trackId: trackId, createdAt: 1000);
  }

  Future<void> addItem({
    String playlistItemId = 'item-1',
    String playlistId = 'playlist-1',
    String trackId = 'track-1',
    int addedAt = 1000,
  }) {
    return repository.addPlaylistItem(
      playlistItemId: playlistItemId,
      playlistId: playlistId,
      trackId: trackId,
      addedAt: addedAt,
    );
  }

  test('creates and retrieves a Playlist', () async {
    await createPlaylist(
      description: 'A test description',
      createdAt: 1000,
      updatedAt: 2000,
    );

    final playlist = await repository.getById('playlist-1');

    expect(playlist, isNotNull);
    expect(playlist!.playlistId, 'playlist-1');
    expect(playlist.name, 'Test Playlist');
    expect(playlist.description, 'A test description');
    expect(playlist.createdAt, 1000);
    expect(playlist.updatedAt, 2000);
    expect(playlist.isDeleted, isFalse);
    expect(playlist.deletedAt, isNull);
  });

  test('creates a Playlist with a null description', () async {
    await createPlaylist();

    final playlist = await repository.getById('playlist-1');

    expect(playlist, isNotNull);
    expect(playlist!.description, isNull);
  });

  test('returns null when a Playlist does not exist', () async {
    final playlist = await repository.getById('missing');

    expect(playlist, isNull);
  });

  test('returns active Playlists in deterministic order', () async {
    await createPlaylist(playlistId: 'playlist-b', name: 'Beta');
    await createPlaylist(
      playlistId: 'playlist-a2',
      name: 'Alpha',
      updatedAt: 2000,
    );
    await createPlaylist(
      playlistId: 'playlist-a1',
      name: 'Alpha',
      updatedAt: 2000,
    );

    final playlists = await repository.getActivePlaylists();

    expect(playlists.map((playlist) => playlist.playlistId).toList(), [
      'playlist-a1',
      'playlist-a2',
      'playlist-b',
    ]);
    expect(playlists.every((playlist) => !playlist.isDeleted), isTrue);
  });

  test('returns deleted Playlists separately', () async {
    await createPlaylist(playlistId: 'active');
    await createPlaylist(playlistId: 'deleted');

    await repository.softDeletePlaylist(playlistId: 'deleted', deletedAt: 3000);

    final active = await repository.getActivePlaylists();
    final deleted = await repository.getDeletedPlaylists();

    expect(active.map((playlist) => playlist.playlistId).toList(), ['active']);
    expect(deleted.map((playlist) => playlist.playlistId).toList(), [
      'deleted',
    ]);
    expect(deleted.single.isDeleted, isTrue);
  });

  test('updates Playlist fields and can clear its description', () async {
    await createPlaylist(description: 'Old description');

    final updated = await repository.updatePlaylist(
      playlistId: 'playlist-1',
      name: 'Updated Playlist',
      description: null,
      updatedAt: 2000,
    );

    final playlist = await repository.getById('playlist-1');

    expect(updated, isTrue);
    expect(playlist, isNotNull);
    expect(playlist!.name, 'Updated Playlist');
    expect(playlist.description, isNull);
    expect(playlist.updatedAt, 2000);
  });

  test('updating a missing Playlist returns false', () async {
    final updated = await repository.updatePlaylist(
      playlistId: 'missing',
      name: 'Updated',
      description: null,
      updatedAt: 2000,
    );

    expect(updated, isFalse);
  });

  test('soft-deletes a Playlist and preserves its Items', () async {
    await createPlaylist();
    await createTrack('track-1');
    await addItem();

    final deleted = await repository.softDeletePlaylist(
      playlistId: 'playlist-1',
      deletedAt: 3000,
    );

    final playlist = await repository.getById('playlist-1');
    final items = await repository.getItemsForPlaylist('playlist-1');

    expect(deleted, isTrue);
    expect(playlist, isNotNull);
    expect(playlist!.isDeleted, isTrue);
    expect(playlist.deletedAt, 3000);
    expect(playlist.updatedAt, 3000);
    expect(items, hasLength(1));
  });

  test('soft-deleting a missing Playlist returns false', () async {
    final deleted = await repository.softDeletePlaylist(
      playlistId: 'missing',
      deletedAt: 3000,
    );

    expect(deleted, isFalse);
  });

  test('soft-deleting an already deleted Playlist returns false', () async {
    await createPlaylist();

    await repository.softDeletePlaylist(
      playlistId: 'playlist-1',
      deletedAt: 3000,
    );

    final deleted = await repository.softDeletePlaylist(
      playlistId: 'playlist-1',
      deletedAt: 4000,
    );

    expect(deleted, isFalse);
  });

  test('restores a deleted Playlist and preserves its Items', () async {
    await createPlaylist();
    await createTrack('track-1');
    await addItem();

    await repository.softDeletePlaylist(
      playlistId: 'playlist-1',
      deletedAt: 3000,
    );

    final restored = await repository.restorePlaylist(
      playlistId: 'playlist-1',
      restoredAt: 4000,
    );

    final playlist = await repository.getById('playlist-1');
    final items = await repository.getItemsForPlaylist('playlist-1');

    expect(restored, isTrue);
    expect(playlist, isNotNull);
    expect(playlist!.isDeleted, isFalse);
    expect(playlist.deletedAt, isNull);
    expect(playlist.updatedAt, 4000);
    expect(items, hasLength(1));
  });

  test('restoring an active Playlist returns false', () async {
    await createPlaylist();

    final restored = await repository.restorePlaylist(
      playlistId: 'playlist-1',
      restoredAt: 4000,
    );

    expect(restored, isFalse);
  });

  test('restoring a missing Playlist returns false', () async {
    final restored = await repository.restorePlaylist(
      playlistId: 'missing',
      restoredAt: 4000,
    );

    expect(restored, isFalse);
  });

  test(
    'permanently deletes a Playlist and its Items, not its Tracks',
    () async {
      await createPlaylist();
      await createTrack('track-1');
      await addItem();

      final deleted = await repository.permanentlyDeletePlaylist('playlist-1');

      expect(deleted, isTrue);
      expect(await repository.getById('playlist-1'), isNull);
      expect(await repository.getItemsForPlaylist('playlist-1'), isEmpty);

      // A Track is not owned by a Playlist.
      expect(await database.tracksDao.getById('track-1'), isNotNull);
    },
  );

  test('permanently deleting a missing Playlist returns false', () async {
    final deleted = await repository.permanentlyDeletePlaylist('missing');

    expect(deleted, isFalse);
  });

  test('adds Items at the end and allows duplicate Tracks', () async {
    await createPlaylist();
    await createTrack('track-1');

    await addItem(playlistItemId: 'item-1');
    await addItem(playlistItemId: 'item-2');

    final items = await repository.getItemsForPlaylist('playlist-1');

    expect(items, hasLength(2));
    expect(items.map((item) => item.trackId).toList(), ['track-1', 'track-1']);
    expect(items.map((item) => item.position).toList(), [0, 1]);
    expect(items.map((item) => item.playlistItemId).toList(), [
      'item-1',
      'item-2',
    ]);
  });

  test('returns Items in position order', () async {
    await createPlaylist();
    await createTrack('track-1');
    await createTrack('track-2');
    await createTrack('track-3');

    await addItem(playlistItemId: 'item-3', trackId: 'track-3');
    await addItem(playlistItemId: 'item-1', trackId: 'track-1');
    await addItem(playlistItemId: 'item-2', trackId: 'track-2');

    final items = await repository.getItemsForPlaylist('playlist-1');

    expect(items.map((item) => item.position).toList(), [0, 1, 2]);
    expect(items.map((item) => item.trackId).toList(), [
      'track-3',
      'track-1',
      'track-2',
    ]);
  });

  test('rejects adding an Item for a missing Playlist', () async {
    await createTrack('track-1');

    await expectLater(addItem(playlistId: 'missing'), throwsA(anything));
  });

  test('rejects adding an Item for a missing Track', () async {
    await createPlaylist();

    await expectLater(addItem(trackId: 'missing'), throwsA(anything));
  });

  test('removes an Item from the specified Playlist', () async {
    await createPlaylist();
    await createTrack('track-1');
    await addItem();

    final removed = await repository.removePlaylistItem(
      playlistId: 'playlist-1',
      playlistItemId: 'item-1',
    );

    expect(removed, isTrue);
    expect(await repository.getItemsForPlaylist('playlist-1'), isEmpty);
  });

  test('removing an Item from another Playlist returns false', () async {
    await createPlaylist();
    await createPlaylist(playlistId: 'playlist-2');
    await createTrack('track-1');
    await addItem();

    final removed = await repository.removePlaylistItem(
      playlistId: 'playlist-2',
      playlistItemId: 'item-1',
    );

    expect(removed, isFalse);
    expect(await repository.getItemsForPlaylist('playlist-1'), hasLength(1));
  });

  test('reorders all Items and normalizes positions', () async {
    await createPlaylist();
    await createTrack('track-1');
    await createTrack('track-2');
    await createTrack('track-3');

    await addItem(playlistItemId: 'item-1', trackId: 'track-1');
    await addItem(playlistItemId: 'item-2', trackId: 'track-2');
    await addItem(playlistItemId: 'item-3', trackId: 'track-3');

    await repository.reorderPlaylistItems(
      playlistId: 'playlist-1',
      orderedPlaylistItemIds: ['item-3', 'item-1', 'item-2'],
    );

    final items = await repository.getItemsForPlaylist('playlist-1');

    expect(items.map((item) => item.playlistItemId).toList(), [
      'item-3',
      'item-1',
      'item-2',
    ]);
    expect(items.map((item) => item.position).toList(), [0, 1, 2]);
  });

  test('rejects an incomplete reorder and preserves current order', () async {
    await createPlaylist();
    await createTrack('track-1');
    await createTrack('track-2');

    await addItem(playlistItemId: 'item-1', trackId: 'track-1');
    await addItem(playlistItemId: 'item-2', trackId: 'track-2');

    await expectLater(
      repository.reorderPlaylistItems(
        playlistId: 'playlist-1',
        orderedPlaylistItemIds: ['item-2'],
      ),
      throwsArgumentError,
    );

    final items = await repository.getItemsForPlaylist('playlist-1');

    expect(items.map((item) => item.playlistItemId).toList(), [
      'item-1',
      'item-2',
    ]);
    expect(items.map((item) => item.position).toList(), [0, 1]);
  });

  test('rejects duplicate IDs in a reorder request', () async {
    await createPlaylist();
    await createTrack('track-1');
    await createTrack('track-2');

    await addItem(playlistItemId: 'item-1', trackId: 'track-1');
    await addItem(playlistItemId: 'item-2', trackId: 'track-2');

    await expectLater(
      repository.reorderPlaylistItems(
        playlistId: 'playlist-1',
        orderedPlaylistItemIds: ['item-1', 'item-1'],
      ),
      throwsArgumentError,
    );
  });

  test('rejects Item IDs belonging to another Playlist', () async {
    await createPlaylist();
    await createPlaylist(playlistId: 'playlist-2');
    await createTrack('track-1');
    await addItem();

    await expectLater(
      repository.reorderPlaylistItems(
        playlistId: 'playlist-2',
        orderedPlaylistItemIds: ['item-1'],
      ),
      throwsArgumentError,
    );
  });

  test('accepts an empty reorder for an empty Playlist', () async {
    await createPlaylist();

    await expectLater(
      repository.reorderPlaylistItems(
        playlistId: 'playlist-1',
        orderedPlaylistItemIds: [],
      ),
      completes,
    );
  });

  test('counts all Playlists including deleted ones', () async {
    expect(await repository.countAll(), 0);

    await createPlaylist(playlistId: 'playlist-1');
    await createPlaylist(playlistId: 'playlist-2');

    await repository.softDeletePlaylist(
      playlistId: 'playlist-2',
      deletedAt: 3000,
    );

    expect(await repository.countAll(), 2);
  });
}
