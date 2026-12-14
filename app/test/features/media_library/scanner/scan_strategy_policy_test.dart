import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/models/scan_run_record.dart';
import 'package:local_music_player/core/database/models/source_scan_state_record.dart';
import 'package:local_music_player/features/media_library/scanner/scan_request.dart';
import 'package:local_music_player/features/media_library/scanner/scan_strategy_policy.dart';

void main() {
  group('ScanStrategyPolicy', () {
    const policy = ScanStrategyPolicy();
    const now = 2_000_000_000_000;
    const recentState = SourceScanStateRecord(
      sourceId: 'source-1',
      lastLightCheckAt: null,
      lastSuccessfulScanAt: now - 172800000,
      lastFullScanAt: now - 172800000,
      lastScanId: 'scan-1',
      resumeCheckpoint: null,
    );

    test('requires Full when no Source scan state exists', () {
      final decision = policy.decide(
        sourceState: null,
        nowUtcMilliseconds: now,
      );

      expect(decision.mode, ScanMode.full);
      expect(decision.reasonCode, 'FULL_BASELINE_MISSING');
    });

    test('requires Full when the Source has no completed Full baseline', () {
      const state = SourceScanStateRecord(
        sourceId: 'source-1',
        lastLightCheckAt: null,
        lastSuccessfulScanAt: now,
        lastFullScanAt: null,
        lastScanId: 'scan-1',
        resumeCheckpoint: null,
      );

      final decision = policy.decide(
        sourceState: state,
        nowUtcMilliseconds: now,
      );

      expect(decision.mode, ScanMode.full);
      expect(decision.reasonCode, 'FULL_BASELINE_MISSING');
    });

    test('uses Incremental while the Full baseline is within the interval', () {
      final decision = policy.decide(
        sourceState: recentState,
        nowUtcMilliseconds: now,
      );

      expect(decision.mode, ScanMode.incremental);
      expect(decision.reasonCode, 'INCREMENTAL_DEFAULT');
    });

    test('requires Full at the exact reconciliation interval boundary', () {
      const state = SourceScanStateRecord(
        sourceId: 'source-1',
        lastLightCheckAt: null,
        lastSuccessfulScanAt: null,
        lastFullScanAt: now - 2592000000,
        lastScanId: 'scan-1',
        resumeCheckpoint: null,
      );

      final decision = policy.decide(
        sourceState: state,
        nowUtcMilliseconds: now,
      );

      expect(decision.mode, ScanMode.full);
      expect(decision.reasonCode, 'FULL_RECONCILIATION_DUE');
    });

    test('requires Full when the persisted timestamp is in the future', () {
      const state = SourceScanStateRecord(
        sourceId: 'source-1',
        lastLightCheckAt: null,
        lastSuccessfulScanAt: null,
        lastFullScanAt: now + 1,
        lastScanId: 'scan-1',
        resumeCheckpoint: null,
      );

      final decision = policy.decide(
        sourceState: state,
        nowUtcMilliseconds: now,
      );

      expect(decision.mode, ScanMode.full);
      expect(decision.reasonCode, 'FULL_BASELINE_CLOCK_INVALID');
    });

    test('retries a failed Full attempt before using Incremental', () {
      const failedFull = ScanRunRecord(
        scanId: 'failed-full',
        sourceId: 'source-1',
        scanType: ScanType.full,
        status: ScanRunStatus.failed,
        startedAt: now - 100,
        updatedAt: now - 50,
        finishedAt: now - 50,
        filesDiscovered: 20,
        filesNew: 0,
        filesChanged: 0,
        errorCount: 1,
      );

      final decision = policy.decide(
        sourceState: recentState,
        recentRuns: const [failedFull],
        nowUtcMilliseconds: now,
      );

      expect(decision.mode, ScanMode.full);
      expect(decision.reasonCode, 'FULL_PREVIOUS_ATTEMPT_FAILED');
    });

    test('requires Full when change-history continuity is invalidated', () {
      final decision = policy.decide(
        sourceState: recentState,
        nowUtcMilliseconds: now,
        changeHistoryInvalidated: true,
      );

      expect(decision.mode, ScanMode.full);
      expect(decision.reasonCode, 'CHANGE_HISTORY_INVALID');
    });

    test('keeps Light out of automatic decisions', () {
      final decision = policy.decide(
        sourceState: recentState,
        nowUtcMilliseconds: now,
      );

      expect(decision.mode, isNot(ScanMode.light));
    });
  });
}
