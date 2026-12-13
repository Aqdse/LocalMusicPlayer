/// A playable range of one physical Audio File belonging to a logical Track.
///
/// A whole-file segment has no CUE track ID and null sample boundaries.
/// A CUE-backed segment has a CUE track ID and a non-negative start sample;
/// its end sample may be null for an open-ended final segment.
class TrackAudioFileSegmentRecord {
  const TrackAudioFileSegmentRecord({
    required this.segmentId,
    required this.trackId,
    required this.audioFileId,
    required this.cueSheetTrackId,
    required this.startSample,
    required this.endSample,
    required this.isActive,
    required this.createdAt,
  });

  final String segmentId;
  final String trackId;
  final String audioFileId;
  final String? cueSheetTrackId;
  final int? startSample;
  final int? endSample;
  final bool isActive;
  final int createdAt;

  bool get isWholeFile =>
      cueSheetTrackId == null && startSample == null && endSample == null;
}
