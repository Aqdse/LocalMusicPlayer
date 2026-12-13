import 'package:drift/drift.dart';

import '../schema_v6_database.dart';

/// Persistence operations for a Track's preferred playable segment.
///
/// The composite foreign key in schema v6 guarantees that the selected
/// segment belongs to the same Track as the preference.
class TrackSegmentPreferencesDao extends DatabaseAccessor<SchemaV6Database> {
  TrackSegmentPreferencesDao(super.attachedDatabase);

  Future<TrackSegmentPreference?> getByTrackId(String trackId) {
    return (attachedDatabase.select(
      attachedDatabase.trackSegmentPreferences,
    )..where((preference) => preference.trackId.equals(trackId)))
        .getSingleOrNull();
  }

  /// Returns 0 if the segment is missing or belongs to another Track.
  Future<int> setPreference({
    required String trackId,
    required String segmentId,
    required int selectedAt,
  }) async {
    final segment = await (attachedDatabase.select(
      attachedDatabase.trackAudioFileSegments,
    )..where((row) => row.segmentId.equals(segmentId))).getSingleOrNull();

    if (segment == null || segment.trackId != trackId) {
      return 0;
    }

    return attachedDatabase
        .into(attachedDatabase.trackSegmentPreferences)
        .insertOnConflictUpdate(
          TrackSegmentPreferencesCompanion.insert(
            trackId: trackId,
            segmentId: segmentId,
            selectedAt: selectedAt,
          ),
        );
  }

  Future<int> clearPreference(String trackId) {
    return (attachedDatabase.delete(
      attachedDatabase.trackSegmentPreferences,
    )..where((preference) => preference.trackId.equals(trackId))).go();
  }

  Future<int> clearPreferenceForSegment(String segmentId) {
    return (attachedDatabase.delete(
      attachedDatabase.trackSegmentPreferences,
    )..where((preference) => preference.segmentId.equals(segmentId))).go();
  }
}
