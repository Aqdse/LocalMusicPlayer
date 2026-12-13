/// Current physical-file location, independent of which Source discovered it.
class V6CurrentAudioFileLocation {
  const V6CurrentAudioFileLocation({
    required this.audioFileId,
    required this.locationId,
    required this.locationUri,
    required this.normalizedUri,
  });

  final String audioFileId;
  final String locationId;
  final String locationUri;
  final String normalizedUri;
}

/// Current physical-file association found within one Music Source.
class V6SourceAudioFileLocation {
  const V6SourceAudioFileLocation({
    required this.audioFileId,
    required this.locationId,
    required this.locationUri,
    required this.normalizedUri,
    required this.relativePath,
    required this.firstSeenAt,
    required this.lastSeenAt,
    required this.lastScanId,
    required this.presenceStatus,
  });

  final String audioFileId;
  final String locationId;
  final String locationUri;
  final String normalizedUri;
  final String? relativePath;
  final int firstSeenAt;
  final int lastSeenAt;
  final String? lastScanId;
  final String presenceStatus;
}

/// Active playable segment associated with a physical AudioFile.
class V6ActiveTrackAudioFileSegment {
  const V6ActiveTrackAudioFileSegment({
    required this.segmentId,
    required this.trackId,
    required this.audioFileId,
    required this.cueSheetTrackId,
    required this.startSample,
    required this.endSample,
    required this.createdAt,
  });

  final String segmentId;
  final String trackId;
  final String audioFileId;
  final String? cueSheetTrackId;
  final int? startSample;
  final int? endSample;
  final int createdAt;

  bool get isWholeFile => cueSheetTrackId == null;
  bool get isCueSegment => cueSheetTrackId != null;
}
