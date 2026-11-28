import '../domain/playback_status.dart';

/// Общий контракт для аудиобэкендов LMP.
///
/// Реализации этого интерфейса отвечают за непосредственное
/// управление воспроизведением через конкретный аудиодвижок.
abstract interface class AudioBackend {
  /// Текущее состояние воспроизведения.
  Stream<PlaybackStatus> get playbackStatusStream;

  /// Текущая позиция воспроизведения.
  Stream<Duration> get positionStream;

  /// Общая длительность загруженного трека.
  Stream<Duration?> get durationStream;

  /// Загружает аудиофайл.
  Future<void> loadFile(String path);

  /// Запускает воспроизведение.
  Future<void> play();

  /// Приостанавливает воспроизведение.
  Future<void> pause();

  /// Останавливает воспроизведение.
  Future<void> stop();

  /// Освобождает ресурсы аудиобэкенда.
  Future<void> dispose();
}
