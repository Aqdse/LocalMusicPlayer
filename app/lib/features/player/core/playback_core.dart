import 'dart:async';

import '../domain/playback_status.dart';
import 'audio_backend.dart';

/// Управляющий слой воспроизведения LMP.
///
/// Координирует команды и предоставляет состояние
/// интерфейсу, не завися от конкретного аудиодвижка.
class PlaybackCore {
  final AudioBackend _backend;

  final StreamController<PlaybackStatus> _statusController =
      StreamController<PlaybackStatus>.broadcast();

  StreamSubscription<PlaybackStatus>? _statusSubscription;

  PlaybackStatus _status = PlaybackStatus.idle;

  PlaybackCore({required this._backend}) {
    _statusSubscription = _backend.playbackStatusStream.listen((status) {
      _status = status;
      _statusController.add(status);
    });
  }

  /// Текущее состояние воспроизведения.
  PlaybackStatus get status => _status;

  /// Поток изменений состояния.
  Stream<PlaybackStatus> get statusStream => _statusController.stream;

  /// Позиция воспроизведения.
  Stream<Duration> get positionStream => _backend.positionStream;

  /// Длительность текущего трека.
  Stream<Duration?> get durationStream => _backend.durationStream;

  /// Загружает выбранный файл.
  Future<void> loadTrack(String path) async {
    await _backend.loadFile(path);
  }

  /// Запускает воспроизведение.
  Future<void> play() async {
    await _backend.play();
  }

  /// Приостанавливает воспроизведение.
  Future<void> pause() async {
    await _backend.pause();
  }

  /// Останавливает воспроизведение.
  Future<void> stop() async {
    await _backend.stop();
  }

  /// Освобождает ресурсы управляющего слоя.
  ///
  /// Сам аудиобэкенд освобождается отдельно владельцем.
  Future<void> dispose() async {
    await _statusSubscription?.cancel();
    await _statusController.close();
  }
}
