import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/features/media_library/scanner/scan_work_scheduler.dart';

void main() {
  group('DefaultScanWorkScheduler', () {
    test('serializes file work across Sources', () async {
      final scheduler = DefaultScanWorkScheduler();
      final neverStop = Completer<void>().future;
      var secondAcquired = false;

      final first = await scheduler.acquire(
        shouldStop: () => false,
        stopSignal: neverStop,
      );
      expect(first, isNotNull);

      final secondFuture = scheduler.acquire(
        shouldStop: () => false,
        stopSignal: neverStop,
      );
      unawaited(secondFuture.then((lease) {
        secondAcquired = lease != null;
        lease?.release();
      }));
      await Future<void>.delayed(Duration.zero);
      expect(secondAcquired, isFalse);

      first!.release();
      final second = await secondFuture;
      expect(second, isNotNull);
      expect(secondAcquired, isTrue);
    });

    test('pause or cancel removes a waiter queued behind another Source', () async {
      final scheduler = DefaultScanWorkScheduler();
      final first = await scheduler.acquire(
        shouldStop: () => false,
        stopSignal: Completer<void>().future,
      );
      expect(first, isNotNull);

      final stop = Completer<void>();
      final waiting = scheduler.acquire(
        shouldStop: () => stop.isCompleted,
        stopSignal: stop.future,
      );
      await Future<void>.delayed(Duration.zero);
      stop.complete();

      expect(await waiting.timeout(const Duration(seconds: 1)), isNull);

      final thirdFuture = scheduler.acquire(
        shouldStop: () => false,
        stopSignal: Completer<void>().future,
      );
      await Future<void>.delayed(Duration.zero);
      first!.release();

      final third = await thirdFuture.timeout(const Duration(seconds: 1));
      expect(third, isNotNull);
      third!.release();
    });

    test('defers new work while playback is loading or buffering', () async {
      final resumed = StreamController<void>();
      var playbackCritical = true;
      final scheduler = DefaultScanWorkScheduler(
        isPlaybackCritical: () => playbackCritical,
        playbackResumed: () => resumed.stream,
      );
      final pending = scheduler.acquire(
        shouldStop: () => false,
        stopSignal: Completer<void>().future,
      );
      await Future<void>.delayed(Duration.zero);
      playbackCritical = false;
      resumed.add(null);

      final lease = await pending.timeout(const Duration(seconds: 1));
      expect(lease, isNotNull);
      lease!.release();
      await resumed.close();
    });

    test('pause or cancel interrupts playback wait and releases the slot', () async {
      final resumed = StreamController<void>();
      var playbackCritical = true;
      final scheduler = DefaultScanWorkScheduler(
        isPlaybackCritical: () => playbackCritical,
        playbackResumed: () => resumed.stream,
      );
      final stop = Completer<void>();
      final pending = scheduler.acquire(
        shouldStop: () => stop.isCompleted,
        stopSignal: stop.future,
      );
      await Future<void>.delayed(Duration.zero);
      stop.complete();

      expect(await pending.timeout(const Duration(seconds: 1)), isNull);

      playbackCritical = false;
      final next = await scheduler.acquire(
        shouldStop: () => false,
        stopSignal: Completer<void>().future,
      ).timeout(const Duration(seconds: 1));
      expect(next, isNotNull);
      next!.release();
      await resumed.close();
    });

    test('reports playback deferral and slot acquisition', () async {
      final resumed = StreamController<void>();
      var playbackCritical = true;
      final events = <String>[];
      final scheduler = DefaultScanWorkScheduler(
        isPlaybackCritical: () => playbackCritical,
        playbackResumed: () => resumed.stream,
      );
      final pending = scheduler.acquire(
        shouldStop: () => false,
        stopSignal: Completer<void>().future,
        onDiagnostic: (message) async => events.add(message),
      );
      await Future<void>.delayed(Duration.zero);
      playbackCritical = false;
      resumed.add(null);

      final lease = await pending.timeout(const Duration(seconds: 1));
      expect(events, contains('RESOURCE wait=PLAYBACK_LOADING_OR_BUFFERING'));
      expect(events, contains('RESOURCE acquired maxConcurrentFileProcessing=1'));
      lease!.release();
      await resumed.close();
    });

    test('lease release is idempotent', () async {
      final scheduler = DefaultScanWorkScheduler();
      final lease = await scheduler.acquire(
        shouldStop: () => false,
        stopSignal: Completer<void>().future,
      );
      lease!.release();
      lease.release();

      final next = await scheduler.acquire(
        shouldStop: () => false,
        stopSignal: Completer<void>().future,
      );
      expect(next, isNotNull);
      next!.release();
    });
  });
}
