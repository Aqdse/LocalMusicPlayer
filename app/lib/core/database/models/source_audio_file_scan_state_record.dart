/// Minimal durable state used to decide whether a file can be skipped
/// when resuming a scan of a particular source.
class SourceAudioFileScanStateRecord {
  const SourceAudioFileScanStateRecord({
    required this.sourceId,
    required this.audioFileId,
    required this.locationId,
    required this.lastScanId,
    required this.fileSize,
    required this.modifiedAt,
  });

  final String sourceId;
  final String audioFileId;
  final String locationId;
  final String? lastScanId;
  final int? fileSize;
  final int? modifiedAt;
}
