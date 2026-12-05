import '../contracts/playlist_repository.dart';
import '../daos/playlists_dao.dart';
import '../database.dart';
import '../models/playlist_item_record.dart';
import '../models/playlist_record.dart';

class DriftPlaylistRepository implements PlaylistRepository {
  DriftPlaylistRepository(this._playlistsDao);

  final PlaylistsDao _playlistsDao;

  @override
  Future<void> createPlaylist({
    required String playlistId,
    required String name,
    String? description,
    required int createdAt,
    required int updatedAt,
  }) async {
    await _playlistsDao.createPlaylist(
      playlistId: playlistId,
      name: name,
      description: description,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  Future<PlaylistRecord?> getById(String playlistId) async {
    final playlist = await _playlistsDao.getById(playlistId);
    return playlist == null ? null : _toPlaylistRecord(playlist);
  }

  @override
  Future<List<PlaylistRecord>> getActivePlaylists() async {
    final playlists = await _playlistsDao.getActivePlaylists();
    return playlists.map(_toPlaylistRecord).toList(growable: false);
  }

  @override
  Future<List<PlaylistRecord>> getDeletedPlaylists() async {
    final playlists = await _playlistsDao.getDeletedPlaylists();
    return playlists.map(_toPlaylistRecord).toList(growable: false);
  }

  @override
  Future<bool> updatePlaylist({
    required String playlistId,
    required String name,
    required String? description,
    required int updatedAt,
  }) async {
    final updatedRows = await _playlistsDao.updatePlaylist(
      playlistId: playlistId,
      name: name,
      description: description,
      updatedAt: updatedAt,
    );

    return updatedRows > 0;
  }

  @override
  Future<bool> softDeletePlaylist({
    required String playlistId,
    required int deletedAt,
  }) async {
    final deletedRows = await _playlistsDao.softDeletePlaylist(
      playlistId: playlistId,
      deletedAt: deletedAt,
    );

    return deletedRows > 0;
  }

  @override
  Future<bool> restorePlaylist({
    required String playlistId,
    required int restoredAt,
  }) async {
    final restoredRows = await _playlistsDao.restorePlaylist(
      playlistId: playlistId,
      restoredAt: restoredAt,
    );

    return restoredRows > 0;
  }

  @override
  Future<bool> permanentlyDeletePlaylist(String playlistId) async {
    final deletedRows = await _playlistsDao.permanentlyDeletePlaylist(
      playlistId,
    );

    return deletedRows > 0;
  }

  @override
  Future<void> addPlaylistItem({
    required String playlistItemId,
    required String playlistId,
    required String trackId,
    required int addedAt,
  }) async {
    await _playlistsDao.addPlaylistItem(
      playlistItemId: playlistItemId,
      playlistId: playlistId,
      trackId: trackId,
      addedAt: addedAt,
    );
  }

  @override
  Future<List<PlaylistItemRecord>> getItemsForPlaylist(
    String playlistId,
  ) async {
    final items = await _playlistsDao.getItemsForPlaylist(playlistId);
    return items.map(_toPlaylistItemRecord).toList(growable: false);
  }

  @override
  Future<bool> removePlaylistItem({
    required String playlistId,
    required String playlistItemId,
  }) async {
    final removedRows = await _playlistsDao.removePlaylistItem(
      playlistId: playlistId,
      playlistItemId: playlistItemId,
    );

    return removedRows > 0;
  }

  @override
  Future<void> reorderPlaylistItems({
    required String playlistId,
    required List<String> orderedPlaylistItemIds,
  }) {
    return _playlistsDao.reorderPlaylistItems(
      playlistId: playlistId,
      orderedPlaylistItemIds: orderedPlaylistItemIds,
    );
  }

  @override
  Future<int> countAll() => _playlistsDao.countAll();

  PlaylistRecord _toPlaylistRecord(Playlist playlist) {
    return PlaylistRecord(
      playlistId: playlist.playlistId,
      name: playlist.name,
      description: playlist.description,
      createdAt: playlist.createdAt,
      updatedAt: playlist.updatedAt,
      isDeleted: playlist.isDeleted == 1,
      deletedAt: playlist.deletedAt,
    );
  }

  PlaylistItemRecord _toPlaylistItemRecord(PlaylistItem item) {
    return PlaylistItemRecord(
      playlistItemId: item.playlistItemId,
      playlistId: item.playlistId,
      trackId: item.trackId,
      position: item.position,
      addedAt: item.addedAt,
    );
  }
}
