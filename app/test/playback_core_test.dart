import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/features/player/core/audio_backend.dart';
import 'package:local_music_player/features/player/core/playback_core.dart';
import 'package:local_music_player/features/player/domain/playback_queue.dart';
import 'package:local_music_player/features/player/domain/playback_status.dart';

class FakeAudioBackend implements AudioBackend {
  final StreamController<PlaybackStatus> _statusController =
      StreamController<PlaybackStatus>.broadcast();

  final StreamController<Duration> _positionController =
      StreamController<Duration>.broadcast();

  final StreamController<Duration?> _durationController =
      StreamController<Duration?>.broadcast();

  final List<String> loadedPaths = [];
  final List<Duration> seekPositions = [];
  final List<double> volumeValues = [];

  int playCalls = 0;

  bool failLoading = false;
  Completer<void>? loadGate;

  @override
  Stream<PlaybackStatus> get playbackStatusStream => _statusController.stream;

  @override
  Stream<Duration> get positionStream => _positionController.stream;

  @override
  Stream<Duration?> get durationStream => _durationController.stream;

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
    playCalls++;
    emitStatus(PlaybackStatus.playing);
  }

  @override
  Future<void> seek(Duration position) async {
    seekPositions.add(position);
  }

  @override
  Future<void> setVolume(double volume) async {
    volumeValues.add(volume);
  }

  @override
  Future<void> pause() async {
    emitStatus(PlaybackStatus.paused);
  }

  @override
  Future<void> stop() async {
    emitStatus(PlaybackStatus.idle);
  }

  void emitStatus(PlaybackStatus status) {
    _statusController.add(status);
  }

  @override
  Future<void> dispose() async {
    await _statusController.close();
    await _positionController.close();
    await _durationController.close();
  }
}

void main() {
  late FakeAudioBackend backend;
  late PlaybackCore core;

  setUp(() {
    backend = FakeAudioBackend();
    core = PlaybackCore(backend: backend);
  });

  tearDown(() async {
    await core.dispose();
    await backend.dispose();
  });

  const trackA = QueueTrack(filePath: 'A.mp3', displayName: 'Track A');
  const trackB = QueueTrack(filePath: 'B.mp3', displayName: 'Track B');
  const trackC = QueueTrack(filePath: 'C.mp3', displayName: 'Track C');
  const trackD = QueueTrack(filePath: 'D.mp3', displayName: 'Track D');

  test('seek передаёт позицию в backend и не допускает отрицательное значение', () async {
    await core.loadTrack('A.mp3');

    await core.seek(const Duration(seconds: 37));
    await core.seek(const Duration(seconds: -5));

    expect(backend.seekPositions, [
      const Duration(seconds: 37),
      Duration.zero,
    ]);
  });

  test('seek ничего не делает, если трек ещё не загружен', () async {
    await core.seek(const Duration(seconds: 10));

    expect(backend.seekPositions, isEmpty);
  });

  test('setVolume ограничивает значение диапазоном от 0 до 1', () async {
    await core.setVolume(0.4);
    await core.setVolume(1.5);
    await core.setVolume(-0.2);

    expect(backend.volumeValues, [0.4, 1.0, 0.0]);
    expect(core.volume, 0.0);
  });

  test('setVolume отклоняет NaN и бесконечность', () async {
    await expectLater(core.setVolume(double.nan), throwsArgumentError);
    await expectLater(core.setVolume(double.infinity), throwsArgumentError);

    expect(backend.volumeValues, isEmpty);
    expect(core.volume, 1.0);
  });

  test('добавление в конец и через Play Next сохраняет порядок', () {
    core.addToQueue([trackA, trackB]);
    core.addNext([trackC, trackD]);

    expect(core.queueEntries.map((entry) => entry.track.displayName).toList(), [
      'Track C',
      'Track D',
      'Track A',
      'Track B',
    ]);
  });

  test('очередь запускается без предварительно выбранного трека', () async {
    core.addToQueue([trackA, trackB, trackC]);

    final result = await core.playNext();

    expect(result, isTrue);
    expect(backend.loadedPaths, ['A.mp3']);

    await Future<void>.delayed(Duration.zero);

    expect(backend.playCalls, 1);
    expect(core.currentTrack?.displayName, 'Track A');
    expect(core.queueEntries.length, 2);
    expect(core.queueEntries.first.track.displayName, 'Track B');
  });

  test(
    'playNext запускает следующий трек при активном воспроизведении',
    () async {
      await core.loadTrack('Current.mp3');
      await core.play();
      await Future<void>.delayed(Duration.zero);

      final previousPlayCalls = backend.playCalls;

      core.addToQueue([trackA, trackB]);

      final result = await core.playNext();

      expect(result, isTrue);

      await Future<void>.delayed(Duration.zero);

      expect(backend.playCalls, previousPlayCalls + 1);
      expect(core.queueEntries.length, 1);
      expect(core.queueEntries.first.track.displayName, 'Track B');
      expect(core.currentTrack?.displayName, 'Track A');
    },
  );

  test('Next на паузе загружает трек, не начиная воспроизведение', () async {
    await core.loadTrack('Current.mp3');
    await core.play();
    await Future<void>.delayed(Duration.zero);

    await core.pause();
    await Future<void>.delayed(Duration.zero);

    final previousPlayCalls = backend.playCalls;

    core.addToQueue([trackA, trackB]);

    final result = await core.playNext();

    expect(result, isTrue);
    expect(backend.playCalls, previousPlayCalls);
    expect(backend.loadedPaths.last, 'A.mp3');

    expect(core.currentTrack?.displayName, 'Track A');
    expect(core.queueEntries.length, 2);
  });

  test('повторный Next на паузе пропускает загруженный трек', () async {
    await core.loadTrack('Current.mp3');
    await core.play();
    await Future<void>.delayed(Duration.zero);

    await core.pause();
    await Future<void>.delayed(Duration.zero);

    final previousPlayCalls = backend.playCalls;

    core.addToQueue([trackA, trackB]);

    final firstResult = await core.playNext();

    expect(firstResult, isTrue);
    expect(backend.loadedPaths.last, 'A.mp3');
    expect(core.queueEntries.length, 2);

    final secondResult = await core.playNext();

    expect(secondResult, isTrue);
    expect(backend.loadedPaths.last, 'B.mp3');

    // Первый трек пропущен, второй загружен и ожидает Play.
    expect(core.queueEntries.length, 1);
    expect(core.queueEntries.first.track.displayName, 'Track B');
    expect(core.currentTrack?.displayName, 'Track B');

    // Оба переключения произошли без запуска музыки.
    expect(backend.playCalls, previousPlayCalls);

    await core.play();
    await Future<void>.delayed(Duration.zero);

    expect(backend.playCalls, previousPlayCalls + 1);
    expect(core.queueEntries, isEmpty);
    expect(core.currentTrack?.displayName, 'Track B');
  });

  test('Next на паузе не пропускает последний ожидающий трек', () async {
    await core.loadTrack('Current.mp3');
    await core.play();
    await Future<void>.delayed(Duration.zero);

    await core.pause();
    await Future<void>.delayed(Duration.zero);

    core.addToQueue([trackA]);

    final firstResult = await core.playNext();
    final secondResult = await core.playNext();

    expect(firstResult, isTrue);
    expect(secondResult, isFalse);

    // Единственный ожидающий трек остаётся доступен для Play.
    expect(core.queueEntries.length, 1);
    expect(core.currentTrack?.displayName, 'Track A');
  });

  test('playNext не удаляет трек до подтверждения playing', () async {
    core.addToQueue([trackA, trackB]);

    final result = await core.playNext();

    expect(result, isTrue);
    expect(backend.loadedPaths, ['A.mp3']);

    await Future<void>.delayed(Duration.zero);

    expect(core.queueEntries.length, 1);
    expect(core.currentTrack?.displayName, 'Track A');
  });

  test('ошибка загрузки не удаляет трек из очереди', () async {
    core.addToQueue([trackA, trackB]);
    backend.failLoading = true;

    await expectLater(core.playNext(), throwsA(isA<StateError>()));

    expect(core.queueEntries.length, 2);
    expect(core.queueEntries.first.track.displayName, 'Track A');
    expect(core.currentTrack, isNull);
  });

  test('playNext возвращает false, если очередь пуста', () async {
    final result = await core.playNext();

    expect(result, isFalse);
    expect(backend.loadedPaths, isEmpty);
  });

  test('повторный playNext блокируется во время загрузки', () async {
    core.addToQueue([trackA, trackB]);

    final gate = Completer<void>();
    backend.loadGate = gate;

    final firstOperation = core.playNext();

    await Future<void>.delayed(Duration.zero);

    final secondResult = await core.playNext();

    expect(secondResult, isFalse);
    expect(backend.loadedPaths, isEmpty);

    gate.complete();

    final firstResult = await firstOperation;

    expect(firstResult, isTrue);
    expect(backend.loadedPaths, ['A.mp3']);

    // Загрузка завершилась, но подтверждение playing
    // ещё может находиться в очереди событий.
    expect(core.queueEntries.length, 2);

    await Future<void>.delayed(Duration.zero);

    expect(core.queueEntries.length, 1);
    expect(core.currentTrack?.displayName, 'Track A');
  });
}
