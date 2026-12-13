import '../models/track_audio_file_preference_record.dart';

/// Persists the user's preferred physical Audio File for a logical Track.
///
/// Availability checks and playback selection belong to Media Library / App
/// Core; this contract only stores and retrieves the explicit user choice.
abstract interface class TrackAudioFilePreferenceRepository {
  Future<TrackAudioFilePreferenceRecord?> getByTrackId(String trackId);

  Future<bool> setPreference({
    required String trackId,
    required String audioFileId,
    required int selectedAt,
  });

  Future<bool> clearPreference(String trackId);

  Future<bool> clearPreferenceForAudioFile(String audioFileId);
}
