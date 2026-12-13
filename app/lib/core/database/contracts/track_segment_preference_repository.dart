import '../models/track_segment_preference_record.dart';

/// Persists the user's preferred playable segment for a logical Track.
///
/// The selected segment must belong to the same Track. Availability checks
/// and fallback selection belong to Media Library / App Core.
abstract interface class TrackSegmentPreferenceRepository {
  Future<TrackSegmentPreferenceRecord?> getByTrackId(String trackId);

  /// Stores the preferred segment for [trackId].
  ///
  /// Returns false when the Track or segment does not exist. A segment that
  /// belongs to another Track must be rejected by the persistence layer.
  Future<bool> setPreference({
    required String trackId,
    required String segmentId,
    required int selectedAt,
  });

  Future<bool> clearPreference(String trackId);

  Future<bool> clearPreferenceForSegment(String segmentId);
}
