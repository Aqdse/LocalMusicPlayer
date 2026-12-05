enum MetadataOrigin { user, embedded }

class TrackMetadataRecord {
  const TrackMetadataRecord({
    required this.trackId,
    required this.title,
    required this.titleOrigin,
    required this.titleSourceAudioFileId,
    required this.year,
    required this.yearOrigin,
    required this.yearSourceAudioFileId,
    required this.genre,
    required this.genreOrigin,
    required this.genreSourceAudioFileId,
    required this.comment,
    required this.commentOrigin,
    required this.commentSourceAudioFileId,
    required this.artworkAssetId,
    required this.artworkOrigin,
    required this.artworkSourceAudioFileId,
    required this.updatedAt,
  });

  final String trackId;

  final String? title;
  final MetadataOrigin? titleOrigin;
  final String? titleSourceAudioFileId;

  final int? year;
  final MetadataOrigin? yearOrigin;
  final String? yearSourceAudioFileId;

  final String? genre;
  final MetadataOrigin? genreOrigin;
  final String? genreSourceAudioFileId;

  final String? comment;
  final MetadataOrigin? commentOrigin;
  final String? commentSourceAudioFileId;

  final String? artworkAssetId;
  final MetadataOrigin? artworkOrigin;
  final String? artworkSourceAudioFileId;

  final int updatedAt;
}
