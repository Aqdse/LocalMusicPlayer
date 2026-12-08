import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/storage/storage_file_entry.dart';
import 'package:local_music_player/core/storage/storage_resource_ref.dart';
import 'package:local_music_player/features/media_library/scanner/audio_file_filter.dart';

void main() {
  group('AudioFileFilter', () {
    const filter = AudioFileFilter();

    test('accepts every extension in the v1 allow-list', () {
      for (final extension in AudioFileFilter.supportedExtensions) {
        expect(
          filter.supportsFileName('track$extension'),
          isTrue,
          reason: 'Expected $extension to be supported',
        );
      }
    });

    test('matches extensions without case sensitivity', () {
      expect(filter.supportsFileName('TRACK.MP3'), isTrue);
      expect(filter.supportsFileName('album/Track.FlAc'), isTrue);
      expect(filter.supportsFileName('mix.AIFF'), isTrue);
    });

    test('does not accept unsupported or misleading suffixes', () {
      expect(filter.supportsFileName('cover.jpg'), isFalse);
      expect(filter.supportsFileName('track.mp3.exe'), isFalse);
      expect(filter.supportsFileName('track.aac'), isFalse);
    });

    test('rejects names without a usable extension', () {
      expect(filter.supportsFileName('track'), isFalse);
      expect(filter.supportsFileName('track.'), isFalse);
      expect(filter.supportsFileName('.mp3'), isFalse);
      expect(filter.supportsFileName(''), isFalse);
    });

    test('uses the Storage display name and does not require MIME type', () {
      const entry = StorageFileEntry(
        resource: StorageFileRef(
          locator: 'content://provider/document/123',
          normalizedLocator: 'content://provider/document/123',
        ),
        displayName: 'track.MP3',
      );

      expect(filter.supports(entry), isTrue);
    });

    test('does not treat MIME type as a substitute for the extension', () {
      const entry = StorageFileEntry(
        resource: StorageFileRef(
          locator: 'content://provider/document/123',
          normalizedLocator: 'content://provider/document/123',
        ),
        displayName: 'track.unknown',
        mimeType: 'audio/mpeg',
      );

      expect(filter.supports(entry), isFalse);
    });
  });
}
