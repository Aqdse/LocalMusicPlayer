import '../models/playlist_item_record.dart';
import '../models/playlist_record.dart';

abstract interface class PlaylistRepository {
  Future<void> createPlaylist({
    required String playlistId,
    required String name,
    String? description,
    required int createdAt,
    required int updatedAt,
  });

  Future<PlaylistRecord?> getById(String playlistId);

  Future<List<PlaylistRecord>> getActivePlaylists();

  Future<List<PlaylistRecord>> getDeletedPlaylists();

  Future<bool> updatePlaylist({
    required String playlistId,
    required String name,
    required String? description,
    required int updatedAt,
  });

  Future<bool> softDeletePlaylist({
    required String playlistId,
    required int deletedAt,
  });

  Future<bool> restorePlaylist({
    required String playlistId,
    required int restoredAt,
  });

  Future<bool> permanentlyDeletePlaylist(String playlistId);

  Future<void> addPlaylistItem({
    required String playlistItemId,
    required String playlistId,
    required String trackId,
    required int addedAt,
  });

  Future<List<PlaylistItemRecord>> getItemsForPlaylist(String playlistId);

  Future<bool> removePlaylistItem({
    required String playlistId,
    required String playlistItemId,
  });

  Future<void> reorderPlaylistItems({
    required String playlistId,
    required List<String> orderedPlaylistItemIds,
  });

  Future<int> countAll();
}
