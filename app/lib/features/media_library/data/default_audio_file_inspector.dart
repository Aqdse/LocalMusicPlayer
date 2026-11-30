import 'dart:io';
import 'dart:isolate';

import 'package:audio_metadata_reader/audio_metadata_reader.dart'
    as audio_metadata;

import '../core/audio_file_inspector.dart';
import '../domain/audio_file_properties.dart';
import 'mp3_duration_analyzer.dart';

/// Technical inspection implementation.
///
/// The metadata package is used here only for technical properties. Descriptive
/// embedded tags and artwork remain the responsibility of AudioMetadataService.
class DefaultAudioFileInspector implements AudioFileInspector {
  @override
  Future<AudioFileInspection> inspect(String path) async {
    final values = await Isolate.run(() {
      final file = File(path);

      if (path.toLowerCase().endsWith('.mp3')) {
        final rawMetadata = audio_metadata.readAllMetadata(
          file,
          getImage: false,
        );
        if (rawMetadata is audio_metadata.Mp3Metadata) {
          final bytes = file.readAsBytesSync();
          final inspectedDurationMs =
              Mp3DurationAnalyzer.durationMilliseconds(bytes);
          return <String, int?>{
            'durationMs':
                inspectedDurationMs ?? rawMetadata.duration?.inMilliseconds,
            'bitrate': rawMetadata.bitrate,
            'sampleRate': rawMetadata.samplerate,
          };
        }
      }

      final metadata = audio_metadata.readMetadata(file, getImage: false);
      return <String, int?>{
        'durationMs': metadata.duration?.inMilliseconds,
        'bitrate': metadata.bitrate,
        'sampleRate': metadata.sampleRate,
      };
    });

    return AudioFileInspection.fromProperties(
      AudioFileProperties(
        duration: values['durationMs'] == null
            ? null
            : Duration(milliseconds: values['durationMs']!),
        bitrate: values['bitrate'],
        sampleRate: values['sampleRate'],
      ),
    );
  }
}
