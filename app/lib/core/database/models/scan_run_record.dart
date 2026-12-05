enum ScanType { light, incremental, full }

enum ScanRunStatus { queued, running, paused, completed, failed, cancelled }

class ScanRunRecord {
  const ScanRunRecord({
    required this.scanId,
    required this.sourceId,
    required this.scanType,
    required this.status,
    required this.startedAt,
    required this.updatedAt,
    required this.finishedAt,
    required this.filesDiscovered,
    required this.filesNew,
    required this.filesChanged,
    required this.errorCount,
  });

  final String scanId;
  final String sourceId;
  final ScanType scanType;
  final ScanRunStatus status;
  final int? startedAt;
  final int updatedAt;
  final int? finishedAt;
  final int filesDiscovered;
  final int filesNew;
  final int filesChanged;
  final int errorCount;
}
