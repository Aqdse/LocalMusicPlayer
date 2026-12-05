enum MusicSourceType { folder, singleFile }

enum MusicSourceAccessStatus { available, unavailable, permissionDenied }

class MusicSourceRecord {
  const MusicSourceRecord({
    required this.sourceId,
    required this.sourceUri,
    required this.normalizedSourceUri,
    required this.displayName,
    required this.sourceType,
    required this.accessStatus,
    required this.isEnabled,
    required this.platformAccessDataJson,
    required this.addedAt,
    required this.deletedAt,
  });

  final String sourceId;
  final String sourceUri;
  final String normalizedSourceUri;
  final String displayName;
  final MusicSourceType sourceType;
  final MusicSourceAccessStatus accessStatus;
  final bool isEnabled;
  final String? platformAccessDataJson;
  final int addedAt;
  final int? deletedAt;

  bool get isDeleted => deletedAt != null;
}
