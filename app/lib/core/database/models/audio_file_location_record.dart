enum AudioFileLocationStatus { current, historical }

class AudioFileLocationRecord {
  const AudioFileLocationRecord({
    required this.locationId,
    required this.audioFileId,
    required this.locationUri,
    required this.normalizedUri,
    required this.status,
    required this.validFrom,
    required this.validTo,
  });

  final String locationId;
  final String audioFileId;
  final String locationUri;
  final String normalizedUri;
  final AudioFileLocationStatus status;
  final int validFrom;
  final int? validTo;

  bool get isCurrent => status == AudioFileLocationStatus.current;
}
