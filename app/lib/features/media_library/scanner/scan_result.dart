import 'scan_event.dart';
import 'scan_progress.dart';

/// Final outcome of a Scanner operation.
enum ScanOutcome { completed, paused, cancelled, failed }

/// Terminal result returned when a scan operation stops.
final class ScanResult {
  ScanResult({
    required this.outcome,
    required this.progress,
    required List<ScanIssueCode> issues,
  }) : issues = List.unmodifiable(issues) {
    if (!progress.isTerminal && outcome != ScanOutcome.paused) {
      throw ArgumentError.value(
        progress.status,
        'progress.status',
        'A non-paused result must have a terminal scan status.',
      );
    }
    if (outcome == ScanOutcome.paused &&
        progress.status != ScanStatus.paused) {
      throw ArgumentError.value(
        progress.status,
        'progress.status',
        'A paused result must have paused status.',
      );
    }
    if (outcome == ScanOutcome.completed &&
        progress.status != ScanStatus.completed) {
      throw ArgumentError.value(
        progress.status,
        'progress.status',
        'A completed result must have completed status.',
      );
    }
    if (outcome == ScanOutcome.cancelled &&
        progress.status != ScanStatus.cancelled) {
      throw ArgumentError.value(
        progress.status,
        'progress.status',
        'A cancelled result must have cancelled status.',
      );
    }
    if (outcome == ScanOutcome.failed &&
        progress.status != ScanStatus.failed) {
      throw ArgumentError.value(
        progress.status,
        'progress.status',
        'A failed result must have failed status.',
      );
    }
  }

  final ScanOutcome outcome;
  final ScanProgress progress;
  final List<ScanIssueCode> issues;

  bool get isSuccessful => outcome == ScanOutcome.completed;
}
