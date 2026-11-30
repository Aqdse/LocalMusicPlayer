
import '../domain/audio_file_properties.dart';

abstract interface class AudioFileInspector {
  Future<AudioFileInspection> inspect(String path);
}

class AudioFileInspection {
  final Duration? duration;
  final int? bitrate;
  final int? sampleRate;

  const AudioFileInspection({
    this.duration,
    this.bitrate,
    this.sampleRate,
  });

  // Этот конструктор намеренно НЕ const.
  AudioFileInspection.fromProperties(AudioFileProperties properties)
      : duration = properties.duration,
        bitrate = properties.bitrate,
        sampleRate = properties.sampleRate;

  AudioFileProperties get properties => AudioFileProperties(
        duration: duration,
        bitrate: bitrate,
        sampleRate: sampleRate,
      );
}
