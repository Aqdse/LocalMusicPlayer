import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/features/media_library/domain/audio_file_processing_result.dart';
import 'package:local_music_player/features/media_library/domain/audio_file_properties.dart';
import 'package:local_music_player/features/media_library/domain/audio_track_metadata.dart';

void main() {
  group('AudioFileProcessingResult', () {
    test('completed result allows absent optional metadata values', () {
      const properties = AudioFileProperties();
      const metadata = AudioTrackMetadata();

      const result = AudioFileProcessingResult.completed(
        technicalProperties: properties,
        metadata: metadata,
      );

      expect(result.status, AudioFileProcessingStatus.completed);
      expect(result.isCompleted, isTrue);
      expect(result.hasFailed, isFalse);
      expect(result.isUnsupported, isFalse);
      expect(result.technicalProperties, same(properties));
      expect(result.metadata, same(metadata));
      expect(result.failure, isNull);
    });

    test('failed result can retain successfully read technical properties', () {
      const properties = AudioFileProperties(
        duration: Duration(minutes: 3),
        bitrate: 320000,
        sampleRate: 44100,
      );

      const result = AudioFileProcessingResult.failed(
        failure: AudioFileProcessingFailure.metadataReadFailed,
        technicalProperties: properties,
      );

      expect(result.status, AudioFileProcessingStatus.failed);
      expect(result.isCompleted, isFalse);
      expect(result.hasFailed, isTrue);
      expect(result.technicalProperties, same(properties));
      expect(result.metadata, isNull);
      expect(result.failure, AudioFileProcessingFailure.metadataReadFailed);
    });

    test('failed result can retain metadata read before a later failure', () {
      const metadata = AudioTrackMetadata(title: 'Example');

      const result = AudioFileProcessingResult.failed(
        failure: AudioFileProcessingFailure.unknown,
        metadata: metadata,
      );

      expect(result.metadata, same(metadata));
      expect(result.failure, AudioFileProcessingFailure.unknown);
    });

    test('unsupported result contains no processing data or failure', () {
      const result = AudioFileProcessingResult.unsupported();

      expect(result.status, AudioFileProcessingStatus.unsupported);
      expect(result.isUnsupported, isTrue);
      expect(result.isCompleted, isFalse);
      expect(result.hasFailed, isFalse);
      expect(result.technicalProperties, isNull);
      expect(result.metadata, isNull);
      expect(result.failure, isNull);
    });
  });
}
