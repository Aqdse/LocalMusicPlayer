enum SourceAudioFilePresenceStatus { present, notSeen, unknown }

class SourceAudioFileRecord {
  const SourceAudioFileRecord({
    required this.sourceId,
    required this.audioFileId,
    required this.locationId,
    required this.relativePath,
    required this.firstSeenAt,
    required this.lastSeenAt,
    required this.lastScanId,
    required this.presenceStatus,
  });

  final String sourceId;
  final String audioFileId;
  final String locationId;
  final String? relativePath;
  final int firstSeenAt;
  final int lastSeenAt;
  final String? lastScanId;
  final SourceAudioFilePresenceStatus presenceStatus;

  bool get isPresent => presenceStatus == SourceAudioFilePresenceStatus.present;
}
