enum TrackRecordStatus { active, merged, archived }

class TrackRecord {
  const TrackRecord({
    required this.trackId,
    required this.createdAt,
    required this.updatedAt,
    required this.status,
  });

  final String trackId;
  final int createdAt;
  final int updatedAt;
  final TrackRecordStatus status;
}
