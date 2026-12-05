import '../models/track_record.dart';

abstract interface class TrackRepository {
  Future<void> createTrack({required String trackId, required int createdAt});

  Future<TrackRecord?> getById(String trackId);

  Future<List<TrackRecord>> getByIds(List<String> trackIds);

  Future<List<TrackRecord>> getByStatus(TrackRecordStatus status);

  /// Changes status to active or archived.
  ///
  /// The merged status can only be assigned by a dedicated merge operation.
  /// Returns false when the Track does not exist.
  Future<bool> updateStatus({
    required String trackId,
    required TrackRecordStatus status,
    required int updatedAt,
  });

  Future<int> countAll();

  Future<int> countByStatus(TrackRecordStatus status);
}
