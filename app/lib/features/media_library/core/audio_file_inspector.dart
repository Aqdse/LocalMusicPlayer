/// Публичный контракт технического обследования аудиофайла.
///
/// Сервис не управляет воспроизведением и не выполняет музыкальный DSP-анализ.
abstract interface class AudioFileInspector {
  Future<AudioFileInspection> inspect(String path);
}

/// Результат технического обследования конкретного файла.
class AudioFileInspection {
  final Duration? duration;

  const AudioFileInspection({this.duration});
}
