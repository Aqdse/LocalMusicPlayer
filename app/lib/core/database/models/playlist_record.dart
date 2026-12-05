class PlaylistRecord {
  const PlaylistRecord({
    required this.playlistId,
    required this.name,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    required this.isDeleted,
    required this.deletedAt,
  });

  final String playlistId;
  final String name;
  final String? description;
  final int createdAt;
  final int updatedAt;
  final bool isDeleted;
  final int? deletedAt;
}
