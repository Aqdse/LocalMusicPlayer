class ArtistRecord {
  const ArtistRecord({
    required this.artistId,
    required this.name,
    required this.normalizedName,
    required this.createdAt,
    required this.updatedAt,
  });

  final String artistId;
  final String name;
  final String normalizedName;
  final int createdAt;
  final int updatedAt;
}
