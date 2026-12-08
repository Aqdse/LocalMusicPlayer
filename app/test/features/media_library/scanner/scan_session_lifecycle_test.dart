import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/features/media_library/scanner/scan_progress.dart';
import 'package:local_music_player/features/media_library/scanner/scan_session_lifecycle.dart';

void main() {
  group('ScanSessionLifecycle', () {
    test('starts once and rejects a second start', () {
      final lifecycle = ScanSessionLifecycle();
      expect(lifecycle.status, ScanStatus.queued);
      expect(lifecycle.start(), isTrue);
      expect(lifecycle.status, ScanStatus.running);
      expect(lifecycle.start(), isFalse);
    });

    test('allows only one file operation at a time', () {
      final lifecycle = _runningLifecycle();
      expect(lifecycle.beginFileOperation(), isTrue);
      expect(lifecycle.hasFileOperationInFlight, isTrue);
      expect(lifecycle.beginFileOperation(), isFalse);
      expect(lifecycle.endFileOperation(), isTrue);
      expect(lifecycle.endFileOperation(), isFalse);
    });

    test('pause waits for the active file operation boundary', () {
      final lifecycle = _runningLifecycle();
      expect(lifecycle.beginFileOperation(), isTrue);
      expect(lifecycle.requestPause(), isTrue);
      expect(lifecycle.status, ScanStatus.running);
      expect(lifecycle.beginFileOperation(), isFalse);
      expect(lifecycle.completeRequestedStop(), isFalse);
      expect(lifecycle.endFileOperation(), isTrue);
      expect(lifecycle.completeRequestedStop(), isTrue);
      expect(lifecycle.status, ScanStatus.paused);
      expect(lifecycle.isStopped, isTrue);
    });

    test('pause without active work can be completed immediately', () {
      final lifecycle = _runningLifecycle();
      expect(lifecycle.requestPause(), isTrue);
      expect(lifecycle.completeRequestedStop(), isTrue);
      expect(lifecycle.status, ScanStatus.paused);
    });

    test('cancel waits for the active file operation boundary', () {
      final lifecycle = _runningLifecycle();
      expect(lifecycle.beginFileOperation(), isTrue);
      expect(lifecycle.requestCancel(), isTrue);
      expect(lifecycle.beginFileOperation(), isFalse);
      expect(lifecycle.completeRequestedStop(), isFalse);
      expect(lifecycle.endFileOperation(), isTrue);
      expect(lifecycle.completeRequestedStop(), isTrue);
      expect(lifecycle.status, ScanStatus.cancelled);
    });

    test('cancel supersedes a pending pause', () {
      final lifecycle = _runningLifecycle();
      expect(lifecycle.requestPause(), isTrue);
      expect(lifecycle.requestCancel(), isTrue);
      expect(lifecycle.requestedStop, ScanStopRequest.cancel);
      expect(lifecycle.completeRequestedStop(), isTrue);
      expect(lifecycle.status, ScanStatus.cancelled);
    });

    test('pause cannot downgrade a pending cancellation', () {
      final lifecycle = _runningLifecycle();
      expect(lifecycle.requestCancel(), isTrue);
      expect(lifecycle.requestPause(), isFalse);
      expect(lifecycle.requestedStop, ScanStopRequest.cancel);
    });

    test('a queued session can be cancelled before it starts', () {
      final lifecycle = ScanSessionLifecycle();
      expect(lifecycle.requestCancel(), isTrue);
      expect(lifecycle.status, ScanStatus.cancelled);
      expect(lifecycle.start(), isFalse);
      expect(lifecycle.requestCancel(), isFalse);
    });

    test('successful completion requires running with no active work', () {
      final lifecycle = _runningLifecycle();
      expect(lifecycle.completeSuccessfully(), isTrue);
      expect(lifecycle.status, ScanStatus.completed);
      expect(lifecycle.completeSuccessfully(), isFalse);
      expect(lifecycle.requestPause(), isFalse);
    });

    test('success is rejected while a file operation is active', () {
      final lifecycle = _runningLifecycle();
      expect(lifecycle.beginFileOperation(), isTrue);
      expect(lifecycle.completeSuccessfully(), isFalse);
      expect(lifecycle.status, ScanStatus.running);
    });

    test('failure is rejected while work or a stop request is pending', () {
      final lifecycle = _runningLifecycle();
      expect(lifecycle.beginFileOperation(), isTrue);
      expect(lifecycle.fail(), isFalse);
      expect(lifecycle.endFileOperation(), isTrue);
      expect(lifecycle.requestPause(), isTrue);
      expect(lifecycle.fail(), isFalse);
    });

    test('failure moves a quiescent running session to failed once', () {
      final lifecycle = _runningLifecycle();
      expect(lifecycle.fail(), isTrue);
      expect(lifecycle.status, ScanStatus.failed);
      expect(lifecycle.fail(), isFalse);
      expect(lifecycle.completeRequestedStop(), isFalse);
    });

    test('terminal session states cannot transition again', () {
      for (final finish in <bool Function(ScanSessionLifecycle)>[
        (lifecycle) => lifecycle.completeSuccessfully(),
        (lifecycle) => lifecycle.fail(),
      ]) {
        final lifecycle = _runningLifecycle();
        expect(finish(lifecycle), isTrue);
        expect(lifecycle.requestPause(), isFalse);
        expect(lifecycle.requestCancel(), isFalse);
        expect(lifecycle.beginFileOperation(), isFalse);
      }

      final paused = _runningLifecycle();
      expect(paused.requestPause(), isTrue);
      expect(paused.completeRequestedStop(), isTrue);
      expect(paused.requestCancel(), isFalse);
    });
  });
}

ScanSessionLifecycle _runningLifecycle() {
  final lifecycle = ScanSessionLifecycle();
  expect(lifecycle.start(), isTrue);
  return lifecycle;
}
