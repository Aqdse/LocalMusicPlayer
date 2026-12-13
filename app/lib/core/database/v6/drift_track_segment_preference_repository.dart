import '../contracts/track_segment_preference_repository.dart';
import '../models/track_segment_preference_record.dart';
import 'track_segment_preferences_dao.dart';

/// v6 repository implementation, isolated from the v5 application database.
class DriftTrackSegmentPreferenceRepository
    implements TrackSegmentPreferenceRepository {
  DriftTrackSegmentPreferenceRepository(this._dao);

  final TrackSegmentPreferencesDao _dao;

  @override
  Future<TrackSegmentPreferenceRecord?> getByTrackId(String trackId) async {
    final row = await _dao.getByTrackId(trackId);
    return row == null
        ? null
        : TrackSegmentPreferenceRecord(
            trackId: row.trackId,
            segmentId: row.segmentId,
            selectedAt: row.selectedAt,
          );
  }

  @override
  Future<bool> setPreference({
    required String trackId,
    required String segmentId,
    required int selectedAt,
  }) async {
    return await _dao.setPreference(
          trackId: trackId,
          segmentId: segmentId,
          selectedAt: selectedAt,
        ) >
        0;
  }

  @override
  Future<bool> clearPreference(String trackId) async {
    return await _dao.clearPreference(trackId) > 0;
  }

  @override
  Future<bool> clearPreferenceForSegment(String segmentId) async {
    return await _dao.clearPreferenceForSegment(segmentId) > 0;
  }
}
