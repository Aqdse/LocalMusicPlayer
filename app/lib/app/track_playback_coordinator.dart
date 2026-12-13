import 'package:path/path.dart' as p;

import '../core/database/contracts/track_audio_file_preference_repository.dart';
import '../core/storage/storage_access.dart';
import '../core/storage/storage_resource_ref.dart';
import '../features/media_library/domain/media_library.dart';
import '../features/media_library/domain/media_library_models.dart';

/// Resolves a logical Track to an accessible physical file for playback.
///
/// This is App Core orchestration: Playback Core remains independent from
/// Media Library, Storage and Database contracts.
class TrackPlaybackCoordinator {
  TrackPlaybackCoordinator({
    required MediaLibrary mediaLibrary,
    required TrackAudioFilePreferenceRepository preferences,
    required StorageAccess storageAccess,
  }) : _mediaLibrary = mediaLibrary,
       _preferences = preferences,
       _storageAccess = storageAccess;

  final MediaLibrary _mediaLibrary;
  final TrackAudioFilePreferenceRepository _preferences;
  final StorageAccess _storageAccess;

  Future<ResolvedTrackAudioFile> resolveTrack(String trackId) async {
    final files = await _mediaLibrary.getAudioFilesForTrack(trackId);
    if (files.isEmpty) {
      throw const TrackPlaybackSelectionException(
        'У этого трека нет зарегистрированных аудиофайлов.',
      );
    }

    final preference = await _preferences.getByTrackId(trackId);
    final preferredAudioFileId = preference?.trackId == trackId
        ? preference?.audioFileId
        : null;
    final orderedFiles = _preferredFirst(files, preferredAudioFileId);

    for (final audioFile in orderedFiles) {
      final locator = audioFile.currentLocationLocator?.trim();
      final normalizedLocator =
          audioFile.currentNormalizedLocationLocator?.trim();

      if (locator == null ||
          locator.isEmpty ||
          normalizedLocator == null ||
          normalizedLocator.isEmpty) {
        continue;
      }

      final access = await _storageAccess.checkAccess(
        StorageFileRef(
          locator: locator,
          normalizedLocator: normalizedLocator,
        ),
      );
      if (!access.isAvailable) continue;

      final name = p.basename(locator);
      final extension = p.extension(name).replaceFirst('.', '').toLowerCase();

      return ResolvedTrackAudioFile(
        name: name.isEmpty ? locator : name,
        locator: locator,
        extension: extension,
        sizeBytes: audioFile.fileSize ?? 0,
      );
    }

    throw const TrackPlaybackSelectionException(
      'Не удалось найти доступный аудиофайл для этого трека. '
      'Проверьте расположение файлов и доступ к ним.',
    );
  }

  List<MediaLibraryAudioFile> _preferredFirst(
    List<MediaLibraryAudioFile> files,
    String? preferredAudioFileId,
  ) {
    if (preferredAudioFileId == null) return files;

    final preferredIndex = files.indexWhere(
      (file) => file.audioFileId == preferredAudioFileId,
    );
    if (preferredIndex <= 0) return files;

    return [
      files[preferredIndex],
      ...files.take(preferredIndex),
      ...files.skip(preferredIndex + 1),
    ];
  }
}

class ResolvedTrackAudioFile {
  const ResolvedTrackAudioFile({
    required this.name,
    required this.locator,
    required this.extension,
    required this.sizeBytes,
  });

  final String name;
  final String locator;
  final String extension;
  final int sizeBytes;
}

class TrackPlaybackSelectionException implements Exception {
  const TrackPlaybackSelectionException(this.message);

  final String message;

  @override
  String toString() => message;
}
