class AudioFileMetadataRecord {
  const AudioFileMetadataRecord({
    required this.audioFileId,
    required this.title,
    required this.artist,
    required this.album,
    required this.trackNumber,
    required this.trackTotal,
    required this.year,
    required this.artworkAssetId,
    required this.coverMimeType,
    required this.coverType,
    required this.extraMetadataJson,
    required this.readAt,
  });

  final String audioFileId;
  final String? title;
  final String? artist;
  final String? album;
  final int? trackNumber;
  final int? trackTotal;
  final int? year;
  final String? artworkAssetId;
  final String? coverMimeType;
  final String? coverType;
  final String? extraMetadataJson;
  final int readAt;
}
