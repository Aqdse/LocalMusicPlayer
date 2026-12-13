import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/app/track_playback_coordinator.dart';
import 'package:local_music_player/core/database/contracts/track_audio_file_preference_repository.dart';
import 'package:local_music_player/core/database/models/track_audio_file_preference_record.dart';
import 'package:local_music_player/core/storage/storage_access.dart';
import 'package:local_music_player/core/storage/storage_access_result.dart';
import 'package:local_music_player/core/storage/storage_resource_ref.dart';
import 'package:local_music_player/features/media_library/domain/media_library.dart';
import 'package:local_music_player/features/media_library/domain/media_library_models.dart';

void main() {
  group('TrackPlaybackCoordinator', () {
    test('selects the preferred file first when it is available', () async {
      final harness = _Harness(
        files: [
          _audioFile('audio-a', 'C:/Music/first.flac'),
          _audioFile('audio-b', 'C:/Music/preferred.mp3'),
        ],
        preferredAudioFileId: 'audio-b',
        accessByPath: {
          'C:/Music/first.flac': StorageAccessStatus.available,
          'C:/Music/preferred.mp3': StorageAccessStatus.available,
        },
      );

      final selected = await harness.coordinator.resolveTrack('track-1');

      expect(selected.locator, 'C:/Music/preferred.mp3');
      expect(harness.storage.checkedPaths, ['C:/Music/preferred.mp3']);
      expect(harness.preferences.writeCount, 0);
    });

    test('falls back when the preferred file is unavailable', () async {
      final harness = _Harness(
        files: [
          _audioFile('audio-a', 'C:/Music/alternative.flac'),
          _audioFile('audio-b', 'C:/Music/preferred.mp3'),
        ],
        preferredAudioFileId: 'audio-b',
        accessByPath: {
          'C:/Music/preferred.mp3': StorageAccessStatus.notFound,
          'C:/Music/alternative.flac': StorageAccessStatus.available,
        },
      );

      final selected = await harness.coordinator.resolveTrack('track-1');

      expect(selected.locator, 'C:/Music/alternative.flac');
      expect(
        harness.storage.checkedPaths,
        ['C:/Music/preferred.mp3', 'C:/Music/alternative.flac'],
      );
      expect(harness.preferences.record?.audioFileId, 'audio-b');
      expect(harness.preferences.writeCount, 0);
    });

    test('throws when no physical file is accessible', () async {
      final harness = _Harness(
        files: [
          _audioFile('audio-a', 'C:/Music/first.flac'),
          _audioFile('audio-b', 'C:/Music/second.mp3'),
        ],
        preferredAudioFileId: 'audio-b',
        accessByPath: {
          'C:/Music/first.flac': StorageAccessStatus.notFound,
          'C:/Music/second.mp3': StorageAccessStatus.permissionDenied,
        },
      );

      await expectLater(
        harness.coordinator.resolveTrack('track-1'),
        throwsA(isA<TrackPlaybackSelectionException>()),
      );
      expect(harness.preferences.record?.audioFileId, 'audio-b');
      expect(harness.preferences.writeCount, 0);
    });

    test('throws when Track has no Audio Files', () async {
      final harness = _Harness(
        files: const [],
        preferredAudioFileId: null,
        accessByPath: const {},
      );

      await expectLater(
        harness.coordinator.resolveTrack('track-1'),
        throwsA(isA<TrackPlaybackSelectionException>()),
      );
      expect(harness.storage.checkedPaths, isEmpty);
    });

    test('ignores a preference that does not belong to this Track', () async {
      final harness = _Harness(
        files: [_audioFile('audio-a', 'C:/Music/first.flac')],
        preferredAudioFileId: 'audio-from-another-track',
        accessByPath: {
          'C:/Music/first.flac': StorageAccessStatus.available,
        },
      );

      final selected = await harness.coordinator.resolveTrack('track-1');

      expect(selected.locator, 'C:/Music/first.flac');
      expect(harness.storage.checkedPaths, ['C:/Music/first.flac']);
      expect(harness.preferences.writeCount, 0);
    });
  });
}

class _Harness {
  _Harness({
    required List<MediaLibraryAudioFile> files,
    required String? preferredAudioFileId,
    required Map<String, StorageAccessStatus> accessByPath,
  }) {
    mediaLibrary = _FakeMediaLibrary(files);
    preferences = _FakePreferenceRepository(
      preferredAudioFileId == null
          ? null
          : TrackAudioFilePreferenceRecord(
              trackId: 'track-1',
              audioFileId: preferredAudioFileId,
              selectedAt: 100,
            ),
    );
    storage = _FakeStorageAccess(accessByPath);
    coordinator = TrackPlaybackCoordinator(
      mediaLibrary: mediaLibrary,
      preferences: preferences,
      storageAccess: storage,
    );
  }

  late final _FakeMediaLibrary mediaLibrary;
  late final _FakePreferenceRepository preferences;
  late final _FakeStorageAccess storage;
  late final TrackPlaybackCoordinator coordinator;
}

class _FakeMediaLibrary implements MediaLibrary {
  _FakeMediaLibrary(this.files);

  final List<MediaLibraryAudioFile> files;

  @override
  Future<List<MediaLibraryAudioFile>> getAudioFilesForTrack(
    String trackId,
  ) async => files;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePreferenceRepository
    implements TrackAudioFilePreferenceRepository {
  _FakePreferenceRepository(this.record);

  TrackAudioFilePreferenceRecord? record;
  int writeCount = 0;

  @override
  Future<TrackAudioFilePreferenceRecord?> getByTrackId(String trackId) async =>
      record;

  @override
  Future<bool> setPreference({
    required String trackId,
    required String audioFileId,
    required int selectedAt,
  }) async {
    writeCount++;
    return true;
  }

  @override
  Future<bool> clearPreference(String trackId) async {
    writeCount++;
    return true;
  }

  @override
  Future<bool> clearPreferenceForAudioFile(String audioFileId) async {
    writeCount++;
    return true;
  }
}

class _FakeStorageAccess implements StorageAccess {
  _FakeStorageAccess(this.statusByPath);

  final Map<String, StorageAccessStatus> statusByPath;
  final List<String> checkedPaths = [];

  @override
  Future<StorageAccessResult> checkAccess(StorageResourceRef resource) async {
    checkedPaths.add(resource.locator);
    return StorageAccessResult(
      status: statusByPath[resource.locator] ?? StorageAccessStatus.notFound,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

MediaLibraryAudioFile _audioFile(String id, String path) {
  return MediaLibraryAudioFile(
    audioFileId: id,
    trackId: 'track-1',
    currentLocationLocator: path,
    currentNormalizedLocationLocator: path.toLowerCase(),
    fileSize: 1024,
    modifiedAt: 100,
    format: 'flac',
    codec: 'FLAC',
    durationMs: 180000,
    bitrate: 900000,
    sampleRate: 44100,
    channels: 2,
    bitDepth: 16,
    embeddedTitle: null,
    embeddedArtist: null,
    embeddedAlbum: null,
    embeddedTrackNumber: null,
    embeddedYear: null,
    createdAt: 100,
    updatedAt: 100,
  );
}
