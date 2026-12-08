import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/storage/storage_file_entry.dart';
import 'package:local_music_player/core/storage/storage_resource_ref.dart';
import 'package:local_music_player/features/media_library/core/audio_file_inspector.dart';
import 'package:local_music_player/core/audio_file_processor.dart';
import 'package:local_music_player/features/media_library/core/audio_metadata_reader.dart';
import 'package:local_music_player/features/media_library/data/windows/windows_audio_file_processor.dart';
import 'package:local_music_player/features/media_library/domain/audio_file_processing_result.dart';
import 'package:local_music_player/features/media_library/domain/audio_file_properties.dart';
import 'package:local_music_player/features/media_library/domain/audio_track_metadata.dart';

void main() {
  group('WindowsAudioFileProcessor', () {
    const entry = StorageFileEntry(
      resource: StorageFileRef(
        locator: r'C:\Music\track.mp3',
        normalizedLocator: r'c:\music\track.mp3',
      ),
      displayName: 'track.mp3',
      sizeBytes: 1024,
      modifiedAt: 100,
    );

    test('passes the Windows Storage locator to both parser contracts', () async {
      final inspector = _FakeInspector(
        result: const AudioFileInspection(
          duration: Duration(minutes: 3),
          bitrate: 320000,
          sampleRate: 44100,
        ),
      );
      final metadataReader = _FakeMetadataReader(
        result: const AudioTrackMetadata(title: 'Example'),
      );
      final processor = WindowsAudioFileProcessor(
        inspector: inspector,
        metadataReader: metadataReader,
      );

      final result = await processor.process(entry);

      expect(inspector.receivedPath, entry.resource.locator);
      expect(metadataReader.receivedPath, entry.resource.locator);
      expect(result.status, AudioFileProcessingStatus.completed);
      expect(result.technicalProperties?.duration, const Duration(minutes: 3));
      expect(result.metadata?.title, 'Example');
    });

    test('returns inspection failure without running metadata reader', () async {
      final inspector = _FakeInspector(error: StateError('invalid audio'));
      final metadataReader = _FakeMetadataReader();
      final processor = WindowsAudioFileProcessor(
        inspector: inspector,
        metadataReader: metadataReader,
      );

      final result = await processor.process(entry);

      expect(result.failure, AudioFileProcessingFailure.inspectionFailed);
      expect(metadataReader.receivedPath, isNull);
      expect(result.technicalProperties, isNull);
    });

    test('maps missing file during inspection to resource unavailable', () async {
      final processor = WindowsAudioFileProcessor(
        inspector: _FakeInspector(
          error: const FileSystemException('missing'),
        ),
        metadataReader: _FakeMetadataReader(),
      );

      final result = await processor.process(entry);

      expect(result.failure, AudioFileProcessingFailure.resourceUnavailable);
    });

    test('retains technical properties when metadata parsing fails', () async {
      const properties = AudioFileProperties(
        duration: Duration(seconds: 185),
        bitrate: 256000,
        sampleRate: 48000,
      );
      final processor = WindowsAudioFileProcessor(
        inspector: _FakeInspector(
          result: const AudioFileInspection(
            duration: Duration(seconds: 185),
            bitrate: 256000,
            sampleRate: 48000,
          ),
        ),
        metadataReader: _FakeMetadataReader(
          error: FormatException('invalid tags'),
        ),
      );

      final result = await processor.process(entry);

      expect(result.failure, AudioFileProcessingFailure.metadataReadFailed);
      expect(result.technicalProperties?.duration, properties.duration);
      expect(result.technicalProperties?.bitrate, properties.bitrate);
      expect(result.metadata, isNull);
    });

    test('maps file disappearance during metadata parsing to unavailable', () async {
      final processor = WindowsAudioFileProcessor(
        inspector: _FakeInspector(
          result: const AudioFileInspection(sampleRate: 44100),
        ),
        metadataReader: _FakeMetadataReader(
          error: const FileSystemException('file disappeared'),
        ),
      );

      final result = await processor.process(entry);

      expect(result.failure, AudioFileProcessingFailure.resourceUnavailable);
      expect(result.technicalProperties?.sampleRate, 44100);
    });
  });
}

class _FakeInspector implements AudioFileInspector {
  _FakeInspector({this.result, this.error});

  final AudioFileInspection? result;
  final Object? error;
  String? receivedPath;

  @override
  Future<AudioFileInspection> inspect(String path) async {
    receivedPath = path;
    if (error != null) {
      throw error!;
    }
    return result!;
  }
}

class _FakeMetadataReader implements AudioMetadataReader {
  _FakeMetadataReader({this.result, this.error});

  final AudioTrackMetadata? result;
  final Object? error;
  String? receivedPath;

  @override
  Future<AudioTrackMetadata> readMetadata(String path) async {
    receivedPath = path;
    if (error != null) {
      throw error!;
    }
    return result ?? const AudioTrackMetadata();
  }
}
