class TrackArtistRecord {
  const TrackArtistRecord({
    required this.trackId,
    required this.artistId,
    required this.role,
    required this.position,
    required this.origin,
    required this.sourceAudioFileId,
  });

  final String trackId;
  final String artistId;
  final String role;
  final int position;
  final String origin;
  final String? sourceAudioFileId;
}
