import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/features/media_library/scanner/default_scan_session.dart';
import 'package:local_music_player/features/media_library/scanner/scan_event.dart';
import 'package:local_music_player/features/media_library/scanner/scan_progress.dart';
import 'package:local_music_player/features/media_library/scanner/scan_request.dart';
import 'package:local_music_player/features/media_library/scanner/scan_result.dart';

void main() {
  group('DefaultScanSession', () {
    test('starts once and exposes the running snapshot', () async {
      final session = _session();
      expect(session.status, ScanStatus.queued);
      expect(session.start(), isTrue);
      expect(session.status, ScanStatus.running);
      expect(session.start(), isFalse);

      final result = session.result;
      expect(session.completeSuccessfully(), isTrue);
      expect((await result).outcome, ScanOutcome.completed);
    });

    test('replays the latest progress snapshot to a late listener', () async {
      final session = _session();
      session.start();
      session.updateCounters(filesDiscovered: 4, filesNew: 2);

      final event = await session.events.first;
      expect(event, isA<ScanProgressChanged>());
      final progress = (event as ScanProgressChanged).progress;
      expect(progress.filesDiscovered, 4);
      expect(progress.filesNew, 2);
      expect(progress.status, ScanStatus.running);

      session.completeSuccessfully();
    });

    test('a listener after completion receives final progress then done', () async {
      final session = _session();
      session.start();
      session.updateCounters(filesDiscovered: 7);
      session.completeSuccessfully();

      final events = await session.events.toList();
      expect(events, hasLength(1));
      expect(events.single, isA<ScanProgressChanged>());
      final progress = (events.single as ScanProgressChanged).progress;
      expect(progress.status, ScanStatus.completed);
      expect(progress.filesDiscovered, 7);
    });

    test('forwards live issue and progress events to subscribers', () async {
      final session = _session();
      final events = <ScanEvent>[];
      final subscription = session.events.listen(events.add);

      session.start();
      session.addIssue(ScanIssueCode.fileProcessingFailed);
      session.updateCounters(filesDiscovered: 1, errorCount: 1);
      session.completeSuccessfully();
      await subscription.asFuture<void>();

      expect(events.whereType<ScanProgressChanged>().length, 3);
      expect(
        events.whereType<ScanIssueOccurred>().single.code,
        ScanIssueCode.fileProcessingFailed,
      );
      expect(
        events.whereType<ScanProgressChanged>().last.progress.status,
        ScanStatus.completed,
      );
    });

    test('pause completes only after the caller confirms persistence', () async {
      final session = _session();
      session.start();
      expect(session.beginFileOperation(), isTrue);
      expect(await session.pause(), isTrue);
      expect(session.status, ScanStatus.running);
      expect(session.completeRequestedStopAfterPersistence(), isFalse);

      expect(session.endFileOperation(), isTrue);
      expect(session.completeRequestedStopAfterPersistence(), isTrue);
      final result = await session.result;
      expect(result.outcome, ScanOutcome.paused);
      expect(result.progress.status, ScanStatus.paused);
      expect(await session.pause(), isFalse);
    });

    test('cancellation supersedes a pending pause', () async {
      final session = _session();
      session.start();
      expect(await session.pause(), isTrue);
      expect(await session.cancel(), isTrue);
      expect(session.completeRequestedStopAfterPersistence(), isTrue);
      expect((await session.result).outcome, ScanOutcome.cancelled);
    });

    test('queued cancellation waits for persistence before result', () async {
      final session = _session();
      var resultCompleted = false;
      session.result.then((_) => resultCompleted = true);
      expect(await session.cancel(), isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(session.status, ScanStatus.cancelled);
      expect(resultCompleted, isFalse);

      expect(session.completeQueuedCancellationAfterPersistence(), isTrue);
      expect((await session.result).outcome, ScanOutcome.cancelled);
      expect(resultCompleted, isTrue);
    });

    test('successful completion is rejected during file operation', () {
      final session = _session();
      session.start();
      expect(session.beginFileOperation(), isTrue);
      expect(session.completeSuccessfully(), isFalse);
      expect(session.endFileOperation(), isTrue);
      expect(session.completeSuccessfully(), isTrue);
    });

    test('failure returns an immutable unique issue snapshot', () async {
      final session = _session();
      session.start();
      session.addIssue(ScanIssueCode.enumerationFailed);
      session.addIssue(ScanIssueCode.enumerationFailed);
      expect(session.fail(), isTrue);

      final result = await session.result;
      expect(result.outcome, ScanOutcome.failed);
      expect(result.issues, <ScanIssueCode>[ScanIssueCode.enumerationFailed]);
      expect(
        () => result.issues.add(ScanIssueCode.unexpected),
        throwsUnsupportedError,
      );
    });

    test('terminal progress is the last event and stream closes', () async {
      final session = _session();
      final done = expectLater(
        session.events,
        emitsInOrder(<Matcher>[
          isA<ScanProgressChanged>(),
          isA<ScanProgressChanged>(),
          isA<ScanProgressChanged>(),
          emitsDone,
        ]),
      );

      session.start();
      session.completeSuccessfully();
      await done;
    });

    test('counter updates are accepted only while running', () {
      final queued = _session();
      expect(
        () => queued.updateCounters(filesDiscovered: 1),
        throwsStateError,
      );

      final running = _session();
      running.start();
      running.updateCounters(filesDiscovered: 1);
      expect(running.completeSuccessfully(), isTrue);
      expect(
        () => running.updateCounters(filesDiscovered: 2),
        throwsStateError,
      );
    });

    test('counter updates cannot decrease values', () {
      final session = _session();
      session.start();
      session.updateCounters(filesDiscovered: 3, filesNew: 2);
      expect(
        () => session.updateCounters(filesDiscovered: 2),
        throwsArgumentError,
      );
      expect(session.completeSuccessfully(), isTrue);
    });
  });
}

DefaultScanSession _session() => DefaultScanSession(
  initialProgress: const ScanProgress(
    scanId: 'scan-1',
    sourceId: 'source-1',
    mode: ScanMode.full,
    status: ScanStatus.queued,
    filesDiscovered: 0,
    filesNew: 0,
    filesChanged: 0,
    errorCount: 0,
  ),
);
