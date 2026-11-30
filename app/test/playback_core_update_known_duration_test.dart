import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/features/player/core/audio_backend.dart';
import 'package:local_music_player/features/player/core/playback_core.dart';
import 'package:local_music_player/features/player/domain/playback_status.dart';

class _DurationTestBackend implements AudioBackend {
  final _status = StreamController<PlaybackStatus>.broadcast();
  final _position = StreamController<Duration>.broadcast();
  final _duration = StreamController<Duration?>.broadcast();

  @override
  Stream<PlaybackStatus> get playbackStatusStream => _status.stream;

  @override
  Stream<Duration> get positionStream => _position.stream;

  @override
  Stream<Duration?> get durationStream => _duration.stream;

  @override
  Future<void> loadFile(String path) async {
    _duration.add(const Duration(seconds: 10));
    _status.add(PlaybackStatus.loading);
  }

  void emitBackendDuration(Duration? value) => _duration.add(value);

  @override
  Future<void> play() async => _status.add(PlaybackStatus.playing);

  @override
  Future<void> pause() async => _status.add(PlaybackStatus.paused);

  @override
  Future<void> stop() async => _status.add(PlaybackStatus.idle);

  @override
  Future<void> seek(Duration position) async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> dispose() async {
    await _status.close();
    await _position.close();
    await _duration.close();
  }
}

void main() {
  group('PlaybackCore.updateKnownDuration', () {
    late _DurationTestBackend backend;
    late PlaybackCore core;
    late List<Duration?> publishedDurations;
    late StreamSubscription<Duration?> durationSubscription;

    setUp(() {
      backend = _DurationTestBackend();
      core = PlaybackCore(backend: backend);
      publishedDurations = [];
      durationSubscription = core.durationStream.listen(publishedDurations.add);
    });

    tearDown(() async {
      await durationSubscription.cancel();
      await core.dispose();
      await backend.dispose();
    });

    test('accepts duration for the current track and current operation', () async {
      await core.loadTrack('A.mp3');
      await Future<void>.delayed(Duration.zero);
      publishedDurations.clear();

      final duration = const Duration(minutes: 3, seconds: 25);
      final accepted = core.updateKnownDuration(
        duration,
        trackPath: 'A.mp3',
        operationId: core.operationId,
      );

      expect(accepted, isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(publishedDurations, [duration]);
    });

    test('rejects duration when the track path does not match', () async {
      await core.loadTrack('A.mp3');
      await Future<void>.delayed(Duration.zero);
      publishedDurations.clear();

      final accepted = core.updateKnownDuration(
        const Duration(minutes: 4),
        trackPath: 'B.mp3',
        operationId: core.operationId,
      );

      expect(accepted, isFalse);
      await Future<void>.delayed(Duration.zero);
      expect(publishedDurations, isEmpty);
    });

    test('rejects duration from an older playback operation', () async {
      await core.loadTrack('A.mp3');
      final oldOperationId = core.operationId;

      await core.loadTrack('B.mp3');
      await Future<void>.delayed(Duration.zero);
      publishedDurations.clear();

      final accepted = core.updateKnownDuration(
        const Duration(minutes: 4),
        trackPath: 'A.mp3',
        operationId: oldOperationId,
      );

      expect(accepted, isFalse);
      await Future<void>.delayed(Duration.zero);
      expect(publishedDurations, isEmpty);
    });

    test('keeps inspected duration instead of a later backend duration', () async {
      await core.loadTrack('A.mp3');
      await Future<void>.delayed(Duration.zero);

      const inspectedDuration = Duration(minutes: 3, seconds: 25);
      expect(
        core.updateKnownDuration(
          inspectedDuration,
          trackPath: 'A.mp3',
          operationId: core.operationId,
        ),
        isTrue,
      );
      await Future<void>.delayed(Duration.zero);
      publishedDurations.clear();

      backend.emitBackendDuration(const Duration(minutes: 3, seconds: 20));
      await Future<void>.delayed(Duration.zero);

      expect(publishedDurations, isEmpty);
    });

    test('rejects null duration without publishing a value', () async {
      await core.loadTrack('A.mp3');
      await Future<void>.delayed(Duration.zero);
      publishedDurations.clear();

      final accepted = core.updateKnownDuration(
        null,
        trackPath: 'A.mp3',
        operationId: core.operationId,
      );

      expect(accepted, isFalse);
      await Future<void>.delayed(Duration.zero);
      expect(publishedDurations, isEmpty);
    });
  });
}
