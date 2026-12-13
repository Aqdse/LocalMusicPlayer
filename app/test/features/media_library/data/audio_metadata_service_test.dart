import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/features/media_library/data/audio_metadata_service.dart';

void main() {
  group('AudioMetadataService.normalizePositiveInteger', () {
    test('keeps positive integer tag values', () {
      expect(AudioMetadataService.normalizePositiveInteger(1), 1);
      expect(AudioMetadataService.normalizePositiveInteger(42), 42);
    });

    test('treats zero and negative values as absent tags', () {
      expect(AudioMetadataService.normalizePositiveInteger(0), isNull);
      expect(AudioMetadataService.normalizePositiveInteger(-1), isNull);
    });

    test('treats values of unexpected types as absent tags', () {
      expect(AudioMetadataService.normalizePositiveInteger(null), isNull);
      expect(AudioMetadataService.normalizePositiveInteger('2024'), isNull);
      expect(AudioMetadataService.normalizePositiveInteger(3.5), isNull);
    });
  });
}
