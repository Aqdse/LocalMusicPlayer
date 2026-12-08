import '../models/music_source_record.dart';

export 'music_source_uri_conflict_exception.dart';

abstract interface class MusicSourceRepository {
  Future<void> addSource({
    required String sourceId,
    required String sourceUri,
    required String normalizedSourceUri,
    required String displayName,
    required MusicSourceType sourceType,
    required MusicSourceAccessStatus accessStatus,
    required int addedAt,
    bool isEnabled = true,
    String? platformAccessDataJson,
  });

  Future<MusicSourceRecord?> getById(String sourceId);

  Future<List<MusicSourceRecord>> getActiveSources();

  Future<bool> updateSourceLocationAndAccessData({
    required String sourceId,
    required String sourceUri,
    required String normalizedSourceUri,
    required String displayName,
    required MusicSourceAccessStatus accessStatus,
    required String? platformAccessDataJson,
  });

  Future<bool> updateAccessStatus({
    required String sourceId,
    required MusicSourceAccessStatus accessStatus,
  });

  Future<bool> setEnabled({required String sourceId, required bool enabled});

  Future<bool> softDelete({required String sourceId, required int deletedAt});
}
