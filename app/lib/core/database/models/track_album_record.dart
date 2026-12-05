class TrackAlbumRecord {
  const TrackAlbumRecord({
    required this.trackAlbumId,
    required this.trackId,
    required this.albumId,
    required this.discNumber,
    required this.trackNumber,
    required this.origin,
    required this.sourceAudioFileId,
  });

  final String trackAlbumId;
  final String trackId;
  final String albumId;
  final int? discNumber;
  final int? trackNumber;
  final String origin;
  final String? sourceAudioFileId;
}
