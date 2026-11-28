import 'package:just_audio/just_audio.dart';

import '../core/audio_backend.dart';
import '../domain/playback_status.dart';

/// Реализация AudioBackend на основе just_audio.
class PlaybackService implements AudioBackend {
  final AudioPlayer _player = AudioPlayer();

  @override
  Stream<PlaybackStatus> get playbackStatusStream =>
      _player.playerStateStream.map(_mapPlaybackStatus);

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<Duration?> get durationStream => _player.durationStream;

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
    await _player.setFilePath(path);
  }

  @override
  Future<void> play() async {
    await _player.play();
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
    await _player.dispose();
  }
}
