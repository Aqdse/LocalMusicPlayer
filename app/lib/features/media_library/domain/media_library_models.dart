enum MediaLibraryTrackStatus { active, archived, merged, all }

enum MediaLibraryTrackSortField { title, year, createdAt, updatedAt }

enum MediaLibraryMetadataOrigin { user, embedded }

class MediaLibraryTrackQuery {
  const MediaLibraryTrackQuery({
    this.searchText,
    this.status = MediaLibraryTrackStatus.active,
    this.artistId,
    this.albumId,
    this.tagId,
    this.sourceId,
    this.sortField = MediaLibraryTrackSortField.title,
    this.descending = false,
    this.pageSize = 50,
    this.offset = 0,
  });

  final String? searchText;
  final MediaLibraryTrackStatus status;
  final String? artistId;
  final String? albumId;
  final String? tagId;
  final String? sourceId;
  final MediaLibraryTrackSortField sortField;
  final bool descending;
  final int pageSize;
  final int offset;
}

class MediaLibraryTrack {
  const MediaLibraryTrack({
    required this.trackId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.title,
    required this.titleOrigin,
    required this.year,
    required this.yearOrigin,
    required this.genre,
    required this.genreOrigin,
    required this.comment,
    required this.artworkAssetId,
  });

  final String trackId;
  final MediaLibraryTrackStatus status;
  final int createdAt;
  final int updatedAt;

  final String? title;
  final MediaLibraryMetadataOrigin? titleOrigin;

  final int? year;
  final MediaLibraryMetadataOrigin? yearOrigin;

  final String? genre;
  final MediaLibraryMetadataOrigin? genreOrigin;

  final String? comment;
  final String? artworkAssetId;
}

class MediaLibraryTrackPage {
  const MediaLibraryTrackPage({required this.tracks, required this.totalCount});

  final List<MediaLibraryTrack> tracks;
  final int totalCount;
}

class MediaLibraryTrackArtist {
  const MediaLibraryTrackArtist({
    required this.artistId,
    required this.name,
    required this.role,
    required this.position,
    required this.origin,
    required this.sourceAudioFileId,
  });

  final String artistId;
  final String? name;
  final String role;
  final int position;
  final String origin;
  final String? sourceAudioFileId;
}

class MediaLibraryTrackAlbum {
  const MediaLibraryTrackAlbum({
    required this.trackAlbumId,
    required this.albumId,
    required this.title,
    required this.discNumber,
    required this.trackNumber,
    required this.origin,
    required this.sourceAudioFileId,
  });

  final String trackAlbumId;
  final String albumId;
  final String? title;
  final int? discNumber;
  final int? trackNumber;
  final String origin;
  final String? sourceAudioFileId;
}

class MediaLibraryTag {
  const MediaLibraryTag({
    required this.tagId,
    required this.name,
    required this.color,
  });

  final String tagId;
  final String name;
  final String? color;
}

class MediaLibraryAudioFile {
  const MediaLibraryAudioFile({
    required this.audioFileId,
    required this.trackId,
    required this.currentLocationLocator,
    this.currentNormalizedLocationLocator,
    required this.fileSize,
    required this.modifiedAt,
    required this.format,
    required this.codec,
    required this.durationMs,
    required this.bitrate,
    required this.sampleRate,
    required this.channels,
    required this.bitDepth,
    required this.embeddedTitle,
    required this.embeddedArtist,
    required this.embeddedAlbum,
    required this.embeddedTrackNumber,
    required this.embeddedYear,
    required this.createdAt,
    required this.updatedAt,
  });

  final String audioFileId;
  final String? trackId;
  /// Storage locator for the current physical location.
  final String? currentLocationLocator;

  /// Storage-normalized locator paired with [currentLocationLocator].
  final String? currentNormalizedLocationLocator;

  final int? fileSize;
  final int? modifiedAt;
  final String? format;
  final String? codec;

  final int? durationMs;
  final int? bitrate;
  final int? sampleRate;
  final int? channels;
  final int? bitDepth;

  final String? embeddedTitle;
  final String? embeddedArtist;
  final String? embeddedAlbum;
  final int? embeddedTrackNumber;
  final int? embeddedYear;

  final int createdAt;
  final int updatedAt;
}
