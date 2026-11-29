import 'dart:async';

import 'package:just_audio/just_audio.dart';

import '../core/audio_backend.dart';
import '../domain/playback_status.dart';

/// Реализация AudioBackend на основе just_audio.
///
/// Длительность и позиция, сообщаемые здесь, принадлежат аудиобэкенду.
/// Техническая проверка файла выполняется отдельным сервисом Media Library.
class PlaybackService implements AudioBackend {
  final AudioPlayer _player = AudioPlayer();

  final StreamController<Duration?> _durationController =
      StreamController<Duration?>.broadcast();

  late final StreamSubscription<Duration?> _backendDurationSubscription;

  PlaybackService() {
    _backendDurationSubscription = _player.durationStream.listen((duration) {
      _durationController.add(duration);
    });
  }

  @override
  Stream<PlaybackStatus> get playbackStatusStream =>
      _player.playerStateStream.map(_mapPlaybackStatus);

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<Duration?> get durationStream => _durationController.stream;

  PlaybackStatus _mapPlaybackStatus(PlayerState state) {
    switch (state.processingState) {
      case ProcessingState.idle:
        return PlaybackStatus.idle;
      case ProcessingState.loading:
        return PlaybackStatus.loading;
      case ProcessingState.buffering:
        return PlaybackStatus.buffering;
      case ProcessingState.ready:
        return state.playing ? PlaybackStatus.playing : PlaybackStatus.paused;
      case ProcessingState.completed:
        return PlaybackStatus.completed;
    }
  }

  @override
  Future<void> loadFile(String path) async {
    _durationController.add(null);
    await _player.setFilePath(path);
  }

  @override
  Future<void> play() async {
    await _player.play();
  }

  @override
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  @override
  Future<void> setVolume(double volume) async {
    await _player.setVolume(volume);
  }

  @override
  Future<void> pause() async {
    await _player.pause();
  }

  @override
  Future<void> stop() async {
    await _player.stop();
  }

  @override
  Future<void> dispose() async {
    await _backendDurationSubscription.cancel();
    await _player.dispose();
    await _durationController.close();
  }
}
