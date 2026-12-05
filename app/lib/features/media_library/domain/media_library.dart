import 'media_library_models.dart';

abstract interface class MediaLibrary {
  /// Returns a page of logical Tracks from the library.
  Future<MediaLibraryTrackPage> getTracks(MediaLibraryTrackQuery query);

  /// Returns one logical Track or null when it does not exist.
  Future<MediaLibraryTrack?> getTrack(String trackId);

  /// Returns Artists linked to a Track, preserving their order and roles.
  Future<List<MediaLibraryTrackArtist>> getTrackArtists(String trackId);

  /// Returns Album occurrences linked to a Track.
  ///
  /// Repeated occurrences are preserved.
  Future<List<MediaLibraryTrackAlbum>> getTrackAlbums(String trackId);

  /// Returns user-managed Tags assigned to a Track.
  Future<List<MediaLibraryTag>> getTrackTags(String trackId);

  /// Returns one physical Audio File or null when it does not exist.
  Future<MediaLibraryAudioFile?> getAudioFile(String audioFileId);

  /// Returns all physical Audio Files assigned to a Track.
  Future<List<MediaLibraryAudioFile>> getAudioFilesForTrack(String trackId);
}
