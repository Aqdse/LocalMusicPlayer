import 'package:drift/drift.dart';

import '../database.dart';

class PlaylistsDao extends DatabaseAccessor<AppDatabase> {
  PlaylistsDao(super.attachedDatabase);

  /// Creates a Playlist.
  ///
  /// New Playlists are active by default.
  Future<int> createPlaylist({
    required String playlistId,
    required String name,
    String? description,
    required int createdAt,
    required int updatedAt,
  }) {
    return attachedDatabase
        .into(attachedDatabase.playlists)
        .insert(
          PlaylistsCompanion.insert(
            playlistId: playlistId,
            name: name,
            description: Value(description),
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
        );
  }

  /// Returns a Playlist by ID, or null if it does not exist.
  ///
  /// Includes both active and logically deleted Playlists.
  Future<Playlist?> getById(String playlistId) {
    return (attachedDatabase.select(attachedDatabase.playlists)
          ..where((playlist) => playlist.playlistId.equals(playlistId)))
        .getSingleOrNull();
  }

  /// Returns active Playlists in deterministic name and ID order.
  Future<List<Playlist>> getActivePlaylists() {
    return (attachedDatabase.select(attachedDatabase.playlists)
          ..where((playlist) => playlist.isDeleted.equals(0))
          ..orderBy([
            (playlist) => OrderingTerm.asc(playlist.name),
            (playlist) => OrderingTerm.asc(playlist.playlistId),
          ]))
        .get();
  }

  /// Returns logically deleted Playlists in deterministic name and ID order.
  Future<List<Playlist>> getDeletedPlaylists() {
    return (attachedDatabase.select(attachedDatabase.playlists)
          ..where((playlist) => playlist.isDeleted.equals(1))
          ..orderBy([
            (playlist) => OrderingTerm.asc(playlist.name),
            (playlist) => OrderingTerm.asc(playlist.playlistId),
          ]))
        .get();
  }

  /// Updates a Playlist's name, description and update timestamp.
  ///
  /// The description is replaced as supplied, including being set to null.
  /// Returns 0 if the Playlist does not exist.
  Future<int> updatePlaylist({
    required String playlistId,
    required String name,
    required String? description,
    required int updatedAt,
  }) {
    return (attachedDatabase.update(
      attachedDatabase.playlists,
    )..where((playlist) => playlist.playlistId.equals(playlistId))).write(
      PlaylistsCompanion(
        name: Value(name),
        description: Value(description),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  /// Logically deletes an active Playlist.
  ///
  /// Playlist Items are preserved.
  /// Returns 0 if the Playlist does not exist or is already deleted.
  Future<int> softDeletePlaylist({
    required String playlistId,
    required int deletedAt,
  }) {
    return (attachedDatabase.update(attachedDatabase.playlists)..where(
          (playlist) =>
              playlist.playlistId.equals(playlistId) &
              playlist.isDeleted.equals(0),
        ))
        .write(
          PlaylistsCompanion(
            isDeleted: const Value(1),
            deletedAt: Value(deletedAt),
            updatedAt: Value(deletedAt),
          ),
        );
  }

  /// Restores a logically deleted Playlist.
  ///
  /// Playlist Items are preserved.
  /// Returns 0 if the Playlist does not exist or is already active.
  Future<int> restorePlaylist({
    required String playlistId,
    required int restoredAt,
  }) {
    return (attachedDatabase.update(attachedDatabase.playlists)..where(
          (playlist) =>
              playlist.playlistId.equals(playlistId) &
              playlist.isDeleted.equals(1),
        ))
        .write(
          PlaylistsCompanion(
            isDeleted: const Value(0),
            deletedAt: const Value(null),
            updatedAt: Value(restoredAt),
          ),
        );
  }

  /// Permanently deletes a Playlist.
  ///
  /// Playlist Items are deleted by the database's ON DELETE CASCADE.
  /// Tracks and Tags are not deleted.
  ///
  /// Returns 0 if the Playlist does not exist.
  Future<int> permanentlyDeletePlaylist(String playlistId) {
    return (attachedDatabase.delete(
      attachedDatabase.playlists,
    )..where((playlist) => playlist.playlistId.equals(playlistId))).go();
  }

  /// Adds a Playlist Item at the end of the Playlist.
  ///
  /// The next position is calculated inside a transaction.
  /// Duplicate Track IDs in the same Playlist are allowed.
  ///
  /// The database enforces Playlist and Track foreign keys.
  Future<int> addPlaylistItem({
    required String playlistItemId,
    required String playlistId,
    required String trackId,
    required int addedAt,
  }) {
    return attachedDatabase.transaction(() async {
      final result = await attachedDatabase
          .customSelect(
            '''
            SELECT MAX(position) AS max_position
            FROM playlist_items
            WHERE playlist_id = ?
            ''',
            variables: [Variable.withString(playlistId)],
            readsFrom: {attachedDatabase.playlistItems},
          )
          .getSingle();

      final maxPosition = result.read<int?>('max_position');
      final nextPosition = (maxPosition ?? -1) + 1;

      return attachedDatabase
          .into(attachedDatabase.playlistItems)
          .insert(
            PlaylistItemsCompanion.insert(
              playlistItemId: playlistItemId,
              playlistId: playlistId,
              trackId: trackId,
              position: nextPosition,
              addedAt: addedAt,
            ),
          );
    });
  }

  /// Returns the Items of a Playlist in position order.
  Future<List<PlaylistItem>> getItemsForPlaylist(String playlistId) {
    return (attachedDatabase.select(attachedDatabase.playlistItems)
          ..where((item) => item.playlistId.equals(playlistId))
          ..orderBy([
            (item) => OrderingTerm.asc(item.position),
            (item) => OrderingTerm.asc(item.playlistItemId),
          ]))
        .get();
  }

  /// Removes an Item from the specified Playlist.
  ///
  /// Returns 0 if the Item does not exist in that Playlist.
  Future<int> removePlaylistItem({
    required String playlistId,
    required String playlistItemId,
  }) {
    return (attachedDatabase.delete(attachedDatabase.playlistItems)..where(
          (item) =>
              item.playlistId.equals(playlistId) &
              item.playlistItemId.equals(playlistItemId),
        ))
        .go();
  }

  /// Reorders all Items in a Playlist.
  ///
  /// [orderedPlaylistItemIds] must contain every current Item ID exactly once.
  /// Positions are normalized to 0..N-1.
  ///
  /// A temporary position range is used inside a transaction to avoid
  /// collisions with the unique (playlist_id, position) index.
  ///
  /// Throws ArgumentError if the supplied IDs do not exactly match the
  /// current Items of the Playlist.
  Future<void> reorderPlaylistItems({
    required String playlistId,
    required List<String> orderedPlaylistItemIds,
  }) {
    return attachedDatabase.transaction(() async {
      final currentItems =
          await (attachedDatabase.select(attachedDatabase.playlistItems)
                ..where((item) => item.playlistId.equals(playlistId))
                ..orderBy([(item) => OrderingTerm.asc(item.position)]))
              .get();

      final currentIds = currentItems
          .map((item) => item.playlistItemId)
          .toSet();

      final requestedIds = orderedPlaylistItemIds.toSet();

      if (requestedIds.length != orderedPlaylistItemIds.length ||
          requestedIds.length != currentIds.length ||
          !requestedIds.containsAll(currentIds)) {
        throw ArgumentError(
          'The reorder request must contain every Playlist Item ID '
          'exactly once.',
        );
      }

      if (currentItems.isEmpty) {
        return;
      }

      final maxPosition = currentItems
          .map((item) => item.position)
          .reduce((a, b) => a > b ? a : b);

      final offset = maxPosition + currentItems.length + 1;

      // Move every Item into a temporary range above all current positions.
      for (final item in currentItems) {
        await (attachedDatabase.update(attachedDatabase.playlistItems)..where(
              (row) =>
                  row.playlistId.equals(playlistId) &
                  row.playlistItemId.equals(item.playlistItemId),
            ))
            .write(
              PlaylistItemsCompanion(position: Value(item.position + offset)),
            );
      }

      // Assign the requested normalized positions.
      for (var index = 0; index < orderedPlaylistItemIds.length; index++) {
        final itemId = orderedPlaylistItemIds[index];

        await (attachedDatabase.update(attachedDatabase.playlistItems)..where(
              (item) =>
                  item.playlistId.equals(playlistId) &
                  item.playlistItemId.equals(itemId),
            ))
            .write(PlaylistItemsCompanion(position: Value(index)));
      }
    });
  }

  /// Returns the total number of Playlists, including deleted ones.
  Future<int> countAll() async {
    final result = await attachedDatabase
        .customSelect(
          'SELECT COUNT(*) AS playlist_count FROM playlists',
          readsFrom: {attachedDatabase.playlists},
        )
        .getSingle();

    return result.read<int>('playlist_count');
  }
}
