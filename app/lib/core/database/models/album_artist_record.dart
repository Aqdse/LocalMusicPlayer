class AlbumArtistRecord {
  const AlbumArtistRecord({
    required this.albumId,
    required this.artistId,
    required this.role,
    required this.position,
  });

  final String albumId;
  final String artistId;
  final String role;
  final int position;
}
