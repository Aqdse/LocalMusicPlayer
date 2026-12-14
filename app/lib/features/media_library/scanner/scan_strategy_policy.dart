import '../../../core/database/models/scan_run_record.dart';
import '../../../core/database/models/source_scan_state_record.dart';
import 'scan_request.dart';

/// Stable explanation for an automatic strategy decision.
///
/// These values are written to Scanner diagnostics and should not be renamed
/// casually because they are useful when comparing logs across app versions.
enum ScanStrategyReason {
  fullBaselineMissing,
  fullBaselineClockInvalid,
  fullPreviousAttemptFailed,
  fullReconciliationDue,
  changeHistoryInvalid,
  incrementalDefault,
}

extension ScanStrategyReasonCode on ScanStrategyReason {
  String get code => switch (this) {
        ScanStrategyReason.fullBaselineMissing => 'FULL_BASELINE_MISSING',
        ScanStrategyReason.fullBaselineClockInvalid =>
          'FULL_BASELINE_CLOCK_INVALID',
        ScanStrategyReason.fullPreviousAttemptFailed =>
          'FULL_PREVIOUS_ATTEMPT_FAILED',
        ScanStrategyReason.fullReconciliationDue => 'FULL_RECONCILIATION_DUE',
        ScanStrategyReason.changeHistoryInvalid => 'CHANGE_HISTORY_INVALID',
        ScanStrategyReason.incrementalDefault => 'INCREMENTAL_DEFAULT',
      };
}

final class ScanStrategyDecision {
  const ScanStrategyDecision({
    required this.mode,
    required this.reason,
  });

  final ScanMode mode;
  final ScanStrategyReason reason;

  String get reasonCode => reason.code;
}

/// Selects the safest useful scan strategy from persisted Source state.
///
/// This policy chooses what work is required. It does not schedule or pace
/// that work. Light is intentionally excluded from automatic selection:
/// Light ignores changes to known paths and is therefore an explicit
/// add-new-files-only operation, not a safe maintenance default.
final class ScanStrategyPolicy {
  const ScanStrategyPolicy({
    this.fullReconciliationInterval = const Duration(days: 30),
  });

  /// Safety-net interval for a full reconciliation.
  ///
  /// Thirty days is the initial LMP default, not a universal industry rule.
  /// Keep it configurable and revisit it using measured scan cost and
  /// observed missed-change cases.
  final Duration fullReconciliationInterval;

  ScanStrategyDecision decide({
    required SourceScanStateRecord? sourceState,
    required int nowUtcMilliseconds,
    List<ScanRunRecord> recentRuns = const <ScanRunRecord>[],
    bool changeHistoryInvalidated = false,
  }) {
    if (changeHistoryInvalidated) {
      return const ScanStrategyDecision(
        mode: ScanMode.full,
        reason: ScanStrategyReason.changeHistoryInvalid,
      );
    }

    final lastFullScanAt = sourceState?.lastFullScanAt;
    if (lastFullScanAt == null) {
      return const ScanStrategyDecision(
        mode: ScanMode.full,
        reason: ScanStrategyReason.fullBaselineMissing,
      );
    }

    if (lastFullScanAt > nowUtcMilliseconds) {
      return const ScanStrategyDecision(
        mode: ScanMode.full,
        reason: ScanStrategyReason.fullBaselineClockInvalid,
      );
    }

    final latestFullRun = recentRuns
        .where((run) => run.scanType == ScanType.full)
        .fold<ScanRunRecord?>(
          null,
          (latest, run) =>
              latest == null || run.updatedAt > latest.updatedAt
                  ? run
                  : latest,
        );
    if (latestFullRun != null &&
        latestFullRun.status == ScanRunStatus.failed &&
        latestFullRun.updatedAt >= lastFullScanAt) {
      return const ScanStrategyDecision(
        mode: ScanMode.full,
        reason: ScanStrategyReason.fullPreviousAttemptFailed,
      );
    }

    if (fullReconciliationInterval.inMicroseconds <= 0) {
      throw ArgumentError.value(
        fullReconciliationInterval,
        'fullReconciliationInterval',
        'The reconciliation interval must be positive.',
      );
    }

    final elapsed = nowUtcMilliseconds - lastFullScanAt;
    if (elapsed >= fullReconciliationInterval.inMilliseconds) {
      return const ScanStrategyDecision(
        mode: ScanMode.full,
        reason: ScanStrategyReason.fullReconciliationDue,
      );
    }

    return const ScanStrategyDecision(
      mode: ScanMode.incremental,
      reason: ScanStrategyReason.incrementalDefault,
    );
  }
}
