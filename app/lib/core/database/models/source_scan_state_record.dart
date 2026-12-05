class SourceScanStateRecord {
  const SourceScanStateRecord({
    required this.sourceId,
    required this.lastLightCheckAt,
    required this.lastSuccessfulScanAt,
    required this.lastFullScanAt,
    required this.lastScanId,
    required this.resumeCheckpoint,
  });

  final String sourceId;
  final int? lastLightCheckAt;
  final int? lastSuccessfulScanAt;
  final int? lastFullScanAt;
  final String? lastScanId;
  final String? resumeCheckpoint;
}
