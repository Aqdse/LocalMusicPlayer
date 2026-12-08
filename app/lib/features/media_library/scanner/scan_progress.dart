import 'scan_request.dart';

/// Public lifecycle states exposed by Media Library Scanner.
enum ScanStatus { queued, running, paused, completed, failed, cancelled }

/// Immutable progress snapshot for one ScanRun.
///
/// No percentage is exposed because Scanner does not know the total number of
/// eligible audio files before enumeration has completed.
final class ScanProgress {
  const ScanProgress({
    required this.scanId,
    required this.sourceId,
    required this.mode,
    required this.status,
    required this.filesDiscovered,
    required this.filesNew,
    required this.filesChanged,
    required this.errorCount,
  }) : assert(filesDiscovered >= 0),
       assert(filesNew >= 0),
       assert(filesChanged >= 0),
       assert(errorCount >= 0);

  final String scanId;
  final String sourceId;
  final ScanMode mode;
  final ScanStatus status;

  /// Supported audio candidates discovered, including resume-skipped files.
  final int filesDiscovered;

  /// Successfully registered new Audio File records.
  final int filesNew;

  /// Successfully updated existing Audio File records or their Locations.
  final int filesChanged;

  /// Processing, persistence and relevant Storage enumeration errors.
  final int errorCount;

  bool get isTerminal =>
      status == ScanStatus.completed ||
      status == ScanStatus.failed ||
      status == ScanStatus.cancelled;
}
