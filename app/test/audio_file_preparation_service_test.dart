import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/app/audio_file_preparation_service.dart';
import 'package:local_music_player/features/media_library/core/audio_file_inspector.dart';
import 'package:local_music_player/features/media_library/core/audio_metadata_reader.dart';
import 'package:local_music_player/features/media_library/domain/audio_track_metadata.dart';

void main() {
  group('AudioFilePreparationService', () {
    test('uses inspected duration in the prepared metadata', () async {
      final service = AudioFilePreparationService(
        inspector: _FakeInspector(
          (_) async => const AudioFileInspection(
            duration: Duration(seconds: 48),
          ),
        ),
        metadataReader: _FakeMetadataReader(
          (_) async => const AudioTrackMetadata(durationMs: 74000),
        ),
      );
      final operation = service.beginOperation();

      final result = await service.prepare('track.mp3', operation: operation);

      expect(result.duration, const Duration(seconds: 48));
      expect(result.metadata.durationMs, 48000);
      expect(service.isCurrent(result), isTrue);
    });

    test('continues with embedded metadata when inspection fails', () async {
      final service = AudioFilePreparationService(
        inspector: _FakeInspector((_) async {
          throw StateError('inspection failed');
        }),
        metadataReader: _FakeMetadataReader(
          (_) async => const AudioTrackMetadata(durationMs: 74000),
        ),
      );
      final operation = service.beginOperation();

      final result = await service.prepare('track.mp3', operation: operation);

      expect(result.duration, const Duration(milliseconds: 74000));
      expect(result.metadata.durationMs, 74000);
    });

    test('invalidates an older preparation when a different track is selected', () async {
      final inspectionCompleter = Completer<AudioFileInspection>();
      final service = AudioFilePreparationService(
        inspector: _FakeInspector((path) {
          if (path == 'first.mp3') return inspectionCompleter.future;
          return Future.value(
            const AudioFileInspection(duration: Duration(seconds: 90)),
          );
        }),
        metadataReader: _FakeMetadataReader(
          (_) async => const AudioTrackMetadata(),
        ),
      );

      final firstOperation = service.beginOperation();
      final firstPreparation = service.prepare(
        'first.mp3',
        operation: firstOperation,
      );

      final secondOperation = service.beginOperation();
      final secondResult = await service.prepare(
        'second.mp3',
        operation: secondOperation,
      );
      inspectionCompleter.complete(
        const AudioFileInspection(duration: Duration(seconds: 50)),
      );
      final firstResult = await firstPreparation;

      expect(firstResult.duration, const Duration(seconds: 50));
      expect(secondResult.duration, const Duration(seconds: 90));
      expect(service.isCurrent(firstResult), isFalse);
      expect(service.isCurrent(secondResult), isTrue);
    });
  });
}

class _FakeInspector implements AudioFileInspector {
  final Future<AudioFileInspection> Function(String path) inspectFile;

  _FakeInspector(this.inspectFile);

  @override
  Future<AudioFileInspection> inspect(String path) => inspectFile(path);
}

class _FakeMetadataReader implements AudioMetadataReader {
  final Future<AudioTrackMetadata> Function(String path) readFileMetadata;

  _FakeMetadataReader(this.readFileMetadata);

  @override
  Future<AudioTrackMetadata> readMetadata(String path) =>
      readFileMetadata(path);
}
