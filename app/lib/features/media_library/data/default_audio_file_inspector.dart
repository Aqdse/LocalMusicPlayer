import 'dart:io';
import 'dart:isolate';

import 'mp3_duration_analyzer.dart';
import '../core/audio_file_inspector.dart';

/// Текущая реализация контракта AudioFileInspector.
/// Тяжёлое чтение файла и подсчёт MPEG-кадров выполняются в отдельном isolate.
class DefaultAudioFileInspector implements AudioFileInspector {
  @override
  Future<AudioFileInspection> inspect(String path) async {
    if (!path.toLowerCase().endsWith('.mp3')) {
      return const AudioFileInspection();
    }

    final durationMs = await Isolate.run(() {
      final bytes = File(path).readAsBytesSync();
      return Mp3DurationAnalyzer.durationMilliseconds(bytes);
    });

    return AudioFileInspection(
      duration: durationMs == null ? null : Duration(milliseconds: durationMs),
    );
  }
}
