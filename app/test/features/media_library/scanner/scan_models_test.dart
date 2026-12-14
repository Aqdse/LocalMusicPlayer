import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/features/media_library/scanner/scan_event.dart';
import 'package:local_music_player/features/media_library/scanner/scan_progress.dart';
import 'package:local_music_player/features/media_library/scanner/scan_request.dart';
import 'package:local_music_player/features/media_library/scanner/scan_result.dart';

void main() {
  group('ScanRequest', () {
    test('keeps the requested Source and scan mode', () {
      const request = ScanRequest(
        sourceId: 'source-1',
        mode: ScanMode.full,
      );

      expect(request.sourceId, 'source-1');
      expect(request.mode, ScanMode.full);
    });

    test('can request automatic strategy selection', () {
      const request = ScanRequest.automatic(sourceId: 'source-1');

      expect(request.sourceId, 'source-1');
      expect(request.mode, ScanMode.automatic);
    });
  });

  group('ScanProgress', () {
    test('exposes counters and does not imply a percentage', () {
      const progress = ScanProgress(
        scanId: 'scan-1',
        sourceId: 'source-1',
        mode: ScanMode.incremental,
        status: ScanStatus.running,
        filesDiscovered: 12,
        filesNew: 3,
        filesChanged: 2,
        errorCount: 1,
      );

      expect(progress.filesDiscovered, 12);
      expect(progress.filesNew, 3);
      expect(progress.filesChanged, 2);
      expect(progress.errorCount, 1);
      expect(progress.isTerminal, isFalse);
    });

    test('recognizes terminal statuses', () {
      for (final status in [
        ScanStatus.completed,
        ScanStatus.failed,
        ScanStatus.cancelled,
      ]) {
        final progress = _progress(status);
        expect(progress.isTerminal, isTrue);
      }

      expect(_progress(ScanStatus.paused).isTerminal, isFalse);
    });
  });

  group('ScanEvent', () {
    test('carries a progress snapshot', () {
      final progress = _progress(ScanStatus.running);
      final event = ScanProgressChanged(progress);

      expect(event.progress, same(progress));
    });

    test('carries a stable issue code without platform exception details', () {
      const event = ScanIssueOccurred(ScanIssueCode.fileProcessingFailed);

      expect(event.code, ScanIssueCode.fileProcessingFailed);
    });
  });

  group('ScanResult', () {
    test('copies issues into an unmodifiable list', () {
      final issues = <ScanIssueCode>[ScanIssueCode.enumerationPartial];
      final result = ScanResult(
        outcome: ScanOutcome.paused,
        progress: _progress(ScanStatus.paused),
        issues: issues,
      );

      issues.clear();

      expect(result.issues, [ScanIssueCode.enumerationPartial]);
      expect(
        () => result.issues.add(ScanIssueCode.unexpected),
        throwsUnsupportedError,
      );
    });

    test('rejects inconsistent terminal outcome and progress', () {
      expect(
        () => ScanResult(
          outcome: ScanOutcome.completed,
          progress: _progress(ScanStatus.failed),
          issues: const [],
        ),
        throwsArgumentError,
      );
    });

    test('allows a paused result with a non-terminal progress snapshot', () {
      final result = ScanResult(
        outcome: ScanOutcome.paused,
        progress: _progress(ScanStatus.paused),
        issues: const [],
      );

      expect(result.outcome, ScanOutcome.paused);
      expect(result.isSuccessful, isFalse);
    });
  });
}

ScanProgress _progress(ScanStatus status) {
  return ScanProgress(
    scanId: 'scan-1',
    sourceId: 'source-1',
    mode: ScanMode.full,
    status: status,
    filesDiscovered: 0,
    filesNew: 0,
    filesChanged: 0,
    errorCount: 0,
  );
}
