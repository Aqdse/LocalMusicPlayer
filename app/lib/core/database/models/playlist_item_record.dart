class PlaylistItemRecord {
  const PlaylistItemRecord({
    required this.playlistItemId,
    required this.playlistId,
    required this.trackId,
    required this.position,
    required this.addedAt,
  });

  final String playlistItemId;
  final String playlistId;
  final String trackId;
  final int position;
  final int addedAt;
}
