import 'package:drift/drift.dart';

import '../database.dart';

class TrackAudioFilePreferencesDao extends DatabaseAccessor<AppDatabase> {
  TrackAudioFilePreferencesDao(super.attachedDatabase);

  /// Saves the preferred Audio File Object for a Track.
  ///
  /// If the Track already has a preference, it is replaced.
  /// The database verifies that the Audio File belongs to the Track.
  ///
  /// This method stores the user's choice. It does not select an Audio File.
  Future<int> setPreference({
    required String trackId,
    required String audioFileId,
    required int selectedAt,
  }) {
    return attachedDatabase
        .into(attachedDatabase.trackAudioFilePreferences)
        .insertOnConflictUpdate(
          TrackAudioFilePreferencesCompanion.insert(
            trackId: trackId,
            audioFileId: audioFileId,
            selectedAt: selectedAt,
          ),
        );
  }

  /// Returns the preferred Audio File Object for a Track,
  /// or null if no preference exists.
  Future<TrackAudioFilePreference?> getByTrackId(String trackId) {
    return (attachedDatabase.select(
      attachedDatabase.trackAudioFilePreferences,
    )..where((item) => item.trackId.equals(trackId))).getSingleOrNull();
  }

  /// Returns the preference referencing an Audio File Object,
  /// or null if the Audio File is not preferred.
  ///
  /// An Audio File belongs to only one Track, and each Track has
  /// at most one preference.
  Future<TrackAudioFilePreference?> getByAudioFileId(String audioFileId) {
    return (attachedDatabase.select(
      attachedDatabase.trackAudioFilePreferences,
    )..where((item) => item.audioFileId.equals(audioFileId))).getSingleOrNull();
  }

  /// Removes the preference for a Track.
  ///
  /// The Track and Audio File Object are not deleted.
  /// Returns 0 if no preference exists.
  Future<int> deleteByTrackId(String trackId) {
    return (attachedDatabase.delete(
      attachedDatabase.trackAudioFilePreferences,
    )..where((item) => item.trackId.equals(trackId))).go();
  }

  /// Removes the preference referencing an Audio File Object.
  ///
  /// This can be used before deleting an Audio File Object,
  /// because the database protects referenced files with ON DELETE RESTRICT.
  /// The Track and Audio File Object are not deleted.
  /// Returns 0 if no preference exists.
  Future<int> deleteByAudioFileId(String audioFileId) {
    return (attachedDatabase.delete(
      attachedDatabase.trackAudioFilePreferences,
    )..where((item) => item.audioFileId.equals(audioFileId))).go();
  }
}
