/// The user's preferred playable segment for a logical Track.
class TrackSegmentPreferenceRecord {
  const TrackSegmentPreferenceRecord({
    required this.trackId,
    required this.segmentId,
    required this.selectedAt,
  });

  final String trackId;
  final String segmentId;
  final int selectedAt;
}
