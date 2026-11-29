import '../domain/playback_status.dart';

/// Фабрика независимых экземпляров аудиобэкенда.
///
/// PlaybackCore использует её для восстановления после зависшей нативной
/// операции: старый экземпляр больше не используется, а создаётся новый.
typedef AudioBackendFactory = AudioBackend Function();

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

  /// Перемещает позицию воспроизведения.
  ///
  /// Реализация должна ограничить позицию длительностью загруженного файла,
  /// если запрошенная позиция выходит за его пределы.
  Future<void> seek(Duration position);

  /// Устанавливает громкость в диапазоне от 0.0 (без звука) до 1.0 (100%).
  Future<void> setVolume(double volume);

  /// Приостанавливает воспроизведение.
  Future<void> pause();

  /// Останавливает воспроизведение.
  Future<void> stop();

  /// Освобождает ресурсы аудиобэкенда.
  Future<void> dispose();
}
