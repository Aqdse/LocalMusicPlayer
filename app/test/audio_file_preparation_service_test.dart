
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/app/audio_file_preparation_service.dart';
import 'package:local_music_player/features/media_library/core/audio_file_inspector.dart';
import 'package:local_music_player/features/media_library/core/audio_metadata_reader.dart';
import 'package:local_music_player/features/media_library/domain/audio_track_metadata.dart';

void main() {
  group('AudioFilePreparationService', () {
    test('keeps inspected technical properties separate from metadata',
        () async {
      final service = AudioFilePreparationService(
        inspector: _FakeInspector(
          (_) async => const AudioFileInspection(
            duration: Duration(seconds: 48),
            bitrate: 320000,
            sampleRate: 44100,
          ),
        ),
        metadataReader: _FakeMetadataReader(
          (_) async => const AudioTrackMetadata(
            title: 'Test track',
            artist: 'Test artist',
            album: 'Test album',
          ),
        ),
      );

      final operation = service.beginOperation();
      final result = await service.prepare(
        'track.mp3',
        operation: operation,
      );

      expect(result.fileProperties.duration, const Duration(seconds: 48));
      expect(result.fileProperties.bitrate, 320000);
      expect(result.fileProperties.sampleRate, 44100);

      expect(result.metadata.title, 'Test track');
      expect(result.metadata.artist, 'Test artist');
      expect(result.metadata.album, 'Test album');

      expect(result.duration, const Duration(seconds: 48));
      expect(service.isCurrent(result), isTrue);
    });

    test('leaves technical properties unknown when inspection fails',
        () async {
      final service = AudioFilePreparationService(
        inspector: _FakeInspector((_) async {
          throw StateError('inspection failed');
        }),
        metadataReader: _FakeMetadataReader(
          (_) async => const AudioTrackMetadata(
            title: 'Test track',
            artist: 'Test artist',
          ),
        ),
      );

      final operation = service.beginOperation();
      final result = await service.prepare(
        'track.mp3',
        operation: operation,
      );

      expect(result.fileProperties.duration, isNull);
      expect(result.fileProperties.bitrate, isNull);
      expect(result.fileProperties.sampleRate, isNull);
      expect(result.duration, isNull);

      expect(result.metadata.title, 'Test track');
      expect(result.metadata.artist, 'Test artist');
    });

    test('invalidates an older preparation when a different track is selected',
        () async {
      final inspectionCompleter = Completer<AudioFileInspection>();

      final service = AudioFilePreparationService(
        inspector: _FakeInspector((path) {
          if (path == 'first.mp3') {
            return inspectionCompleter.future;
          }

          return Future.value(
            const AudioFileInspection(
              duration: Duration(seconds: 90),
            ),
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
        const AudioFileInspection(
          duration: Duration(seconds: 50),
        ),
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
