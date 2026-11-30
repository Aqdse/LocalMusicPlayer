
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/features/player/core/audio_backend.dart';
import 'package:local_music_player/features/player/core/playback_core.dart';
import 'package:local_music_player/features/player/domain/playback_status.dart';

class RecoveryTestBackend implements AudioBackend {
  final StreamController<PlaybackStatus> _status =
      StreamController<PlaybackStatus>.broadcast();

  final StreamController<Duration> _position =
      StreamController<Duration>.broadcast();

  final StreamController<Duration?> _duration =
      StreamController<Duration?>.broadcast();

  final List<String> loadedPaths = [];
  final List<double> volumeValues = [];

  Completer<void>? loadGate;
  bool failLoading = false;
  int disposeCalls = 0;

  @override
  Stream<PlaybackStatus> get playbackStatusStream => _status.stream;

  @override
  Stream<Duration> get positionStream => _position.stream;

  @override
  Stream<Duration?> get durationStream => _duration.stream;

  void emitStatus(PlaybackStatus status) {
    if (!_status.isClosed) {
      _status.add(status);
    }
  }

  void emitPosition(Duration position) {
    if (!_position.isClosed) {
      _position.add(position);
    }
  }

  void emitDuration(Duration? duration) {
    if (!_duration.isClosed) {
      _duration.add(duration);
    }
  }

  @override
  Future<void> loadFile(String path) async {
    if (failLoading) {
      throw StateError('Test loading error');
    }

    await loadGate?.future;

    loadedPaths.add(path);
    emitStatus(PlaybackStatus.loading);
  }

  @override
  Future<void> play() async {
    emitStatus(PlaybackStatus.playing);
  }

  @override
  Future<void> pause() async {
    emitStatus(PlaybackStatus.paused);
  }

  @override
  Future<void> stop() async {
    emitStatus(PlaybackStatus.idle);
  }

  @override
  Future<void> seek(Duration position) async {}

  @override
  Future<void> setVolume(double volume) async {
    volumeValues.add(volume);
  }

  @override
  Future<void> dispose() async {
    // Намеренно не закрываем потоки здесь.
    // Это позволяет тестам имитировать запоздавшие события
    // от уже отключённого backend.
    disposeCalls++;
  }

  Future<void> closeStreams() async {
    if (!_status.isClosed) {
      await _status.close();
    }

    if (!_position.isClosed) {
      await _position.close();
    }

    if (!_duration.isClosed) {
      await _duration.close();
    }
  }
}

void main() {
  group('PlaybackCore backend recovery', () {
    late RecoveryTestBackend initialBackend;
    late RecoveryTestBackend replacementBackend;
    late PlaybackCore core;

    final createdBackends = <RecoveryTestBackend>[];

    setUp(() {
      initialBackend = RecoveryTestBackend();
      replacementBackend = RecoveryTestBackend();

      createdBackends
        ..clear()
        ..add(initialBackend)
        ..add(replacementBackend);
    });

    tearDown(() async {
      await core.dispose();

      for (final backend in createdBackends) {
        await backend.closeStreams();
      }
    });

    test(
      'replaces backend and retries loading after timeout',
      () async {
        initialBackend.loadGate = Completer<void>();

        var factoryCalls = 0;

        core = PlaybackCore(
          backend: initialBackend,
          backendFactory: () {
            factoryCalls++;
            return replacementBackend;
          },
          backendLoadTimeout: const Duration(milliseconds: 50),
        );

        await core.loadTrack('A.mp3');

        expect(factoryCalls, 1);
        expect(initialBackend.loadedPaths, isEmpty);
        expect(replacementBackend.loadedPaths, ['A.mp3']);
        expect(core.currentTrack?.filePath, 'A.mp3');
      },
    );

    test(
      'preserves volume when replacing backend',
      () async {
        initialBackend.loadGate = Completer<void>();

        core = PlaybackCore(
          backend: initialBackend,
          backendFactory: () => replacementBackend,
          backendLoadTimeout: const Duration(milliseconds: 50),
        );

        await core.setVolume(0.35);
        await core.loadTrack('A.mp3');

        expect(initialBackend.volumeValues, [0.35]);
        expect(replacementBackend.volumeValues, [0.35]);
        expect(core.volume, 0.35);
        expect(replacementBackend.loadedPaths, ['A.mp3']);
      },
    );

    test(
      'ignores stale playback status events from old backend',
      () async {
        initialBackend.loadGate = Completer<void>();

        core = PlaybackCore(
          backend: initialBackend,
          backendFactory: () => replacementBackend,
          backendLoadTimeout: const Duration(milliseconds: 50),
        );

        final receivedStatuses = <PlaybackStatus>[];
        final subscription = core.statusStream.listen(receivedStatuses.add);

        await core.loadTrack('A.mp3');

        // Даём новому backend доставить событие loading.
        await Future<void>.delayed(Duration.zero);

        expect(core.status, PlaybackStatus.loading);

        // Старый backend пытается отправить устаревшее событие.
        initialBackend.emitStatus(PlaybackStatus.playing);

        await Future<void>.delayed(Duration.zero);

        // Устаревшее событие не должно изменить состояние.
        expect(core.status, PlaybackStatus.loading);
        expect(receivedStatuses, isNot(contains(PlaybackStatus.playing)));

        await subscription.cancel();
      },
    );

    test(
      'ignores stale position events from old backend',
      () async {
        initialBackend.loadGate = Completer<void>();

        core = PlaybackCore(
          backend: initialBackend,
          backendFactory: () => replacementBackend,
          backendLoadTimeout: const Duration(milliseconds: 50),
        );

        final receivedPositions = <Duration>[];
        final subscription = core.positionStream.listen(receivedPositions.add);

        await core.loadTrack('A.mp3');

        final stalePosition = const Duration(seconds: 42);

        initialBackend.emitPosition(stalePosition);

        await Future<void>.delayed(Duration.zero);

        expect(receivedPositions, isNot(contains(stalePosition)));

        await subscription.cancel();
      },
    );

    test(
      'ignores stale duration events from old backend',
      () async {
        initialBackend.loadGate = Completer<void>();

        core = PlaybackCore(
          backend: initialBackend,
          backendFactory: () => replacementBackend,
          backendLoadTimeout: const Duration(milliseconds: 50),
        );

        final receivedDurations = <Duration?>[];
        final subscription = core.durationStream.listen(receivedDurations.add);

        await core.loadTrack('A.mp3');

        const staleDuration = Duration(minutes: 3);

        initialBackend.emitDuration(staleDuration);

        await Future<void>.delayed(Duration.zero);

        expect(receivedDurations, isNot(contains(staleDuration)));

        await subscription.cancel();
      },
    );
  });
}
