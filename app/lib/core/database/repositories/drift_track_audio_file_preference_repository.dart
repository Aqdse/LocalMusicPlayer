import '../contracts/track_audio_file_preference_repository.dart';
import '../daos/track_audio_file_preferences_dao.dart';
import '../database.dart';
import '../models/track_audio_file_preference_record.dart';

class DriftTrackAudioFilePreferenceRepository
    implements TrackAudioFilePreferenceRepository {
  DriftTrackAudioFilePreferenceRepository(this._dao);

  final TrackAudioFilePreferencesDao _dao;

  @override
  Future<TrackAudioFilePreferenceRecord?> getByTrackId(
    String trackId,
  ) async {
    final preference = await _dao.getByTrackId(trackId);
    return preference == null ? null : _toRecord(preference);
  }

  @override
  Future<bool> setPreference({
    required String trackId,
    required String audioFileId,
    required int selectedAt,
  }) async {
    final affectedRows = await _dao.setPreference(
      trackId: trackId,
      audioFileId: audioFileId,
      selectedAt: selectedAt,
    );
    return affectedRows > 0;
  }

  @override
  Future<bool> clearPreference(String trackId) async {
    return await _dao.deleteByTrackId(trackId) > 0;
  }

  @override
  Future<bool> clearPreferenceForAudioFile(String audioFileId) async {
    return await _dao.deleteByAudioFileId(audioFileId) > 0;
  }

  TrackAudioFilePreferenceRecord _toRecord(
    TrackAudioFilePreference preference,
  ) {
    return TrackAudioFilePreferenceRecord(
      trackId: preference.trackId,
      audioFileId: preference.audioFileId,
      selectedAt: preference.selectedAt,
    );
  }
}
