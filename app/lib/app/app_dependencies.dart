import '../core/database/database.dart';
import '../core/storage/storage_service.dart';
import '../core/database/contracts/album_repository.dart';
import '../core/database/contracts/artist_repository.dart';
import '../core/database/contracts/audio_file_location_repository.dart';
import '../core/database/contracts/audio_file_registration_repository.dart';
import '../core/database/contracts/audio_file_metadata_repository.dart';
import '../core/database/contracts/audio_file_repository.dart';
import '../core/database/contracts/music_source_repository.dart';
import '../core/database/contracts/playlist_repository.dart';
import '../core/database/contracts/scan_repository.dart';
import '../core/database/contracts/source_audio_files_repository.dart';
import '../core/database/contracts/tag_repository.dart';
import '../core/database/contracts/track_metadata_repository.dart';
import '../core/database/contracts/track_repository.dart';
import '../core/database/repositories/drift_album_repository.dart';
import '../core/database/repositories/drift_artist_repository.dart';
import '../core/database/repositories/drift_audio_file_location_repository.dart';
import '../core/database/repositories/drift_audio_file_registration_repository.dart';
import '../core/database/repositories/drift_audio_file_metadata_repository.dart';
import '../core/database/repositories/drift_audio_file_repository.dart';
import '../core/database/repositories/drift_music_source_repository.dart';
import '../core/database/repositories/drift_playlist_repository.dart';
import '../core/database/repositories/drift_scan_repository.dart';
import '../core/database/repositories/drift_source_audio_files_repository.dart';
import '../core/database/repositories/drift_tag_repository.dart';
import '../core/database/repositories/drift_track_metadata_repository.dart';
import '../core/database/repositories/drift_track_repository.dart';
import '../features/media_library/data/default_media_library.dart';
import '../features/media_library/data/default_source_management.dart';
import '../features/media_library/domain/media_library.dart';
import '../features/media_library/domain/source_management.dart';

/// Creates and owns the application's Local Database dependencies.
///
/// App Core constructs repository implementations and feature services,
/// then exposes them through public contracts.
class AppDependencies {
  AppDependencies({AppDatabase? database, StorageService? storageService})
    : database = database ?? AppDatabase() {
    final db = this.database;

    trackRepository = DriftTrackRepository(db.tracksDao);
    audioFileRepository = DriftAudioFileRepository(db.audioFilesDao);
    audioFileLocationRepository = DriftAudioFileLocationRepository(
      db.audioFileLocationsDao,
    );
    audioFileRegistrationRepository = DriftAudioFileRegistrationRepository(
      db.audioFileRegistrationDao,
    );
    musicSourceRepository = DriftMusicSourceRepository(db.musicSourcesDao);
    scanRepository = DriftScanRepository(db.sourceScanDao);
    sourceAudioFilesRepository = DriftSourceAudioFilesRepository(
      db.sourceAudioFilesDao,
    );
    audioFileMetadataRepository = DriftAudioFileMetadataRepository(
      db.audioFileMetadataDao,
    );
    trackMetadataRepository = DriftTrackMetadataRepository(db.trackMetadataDao);
    artistRepository = DriftArtistRepository(db.artistsDao);
    albumRepository = DriftAlbumRepository(db.albumsDao);
    tagRepository = DriftTagRepository(db.tagsDao);
    playlistRepository = DriftPlaylistRepository(db.playlistsDao);

    mediaLibrary = DefaultMediaLibrary(
      trackRepository: trackRepository,
      trackMetadataRepository: trackMetadataRepository,
      audioFileRepository: audioFileRepository,
      audioFileLocationRepository: audioFileLocationRepository,
      audioFileMetadataRepository: audioFileMetadataRepository,
      artistRepository: artistRepository,
      albumRepository: albumRepository,
      tagRepository: tagRepository,
    );

    sourceManagement = storageService == null
        ? null
        : DefaultSourceManagement(
            musicSourceRepository: musicSourceRepository,
            storageService: storageService,
          );
  }

  final AppDatabase database;

  late final TrackRepository trackRepository;
  late final AudioFileRepository audioFileRepository;
  late final AudioFileLocationRepository audioFileLocationRepository;
  late final AudioFileRegistrationRepository audioFileRegistrationRepository;
  late final MusicSourceRepository musicSourceRepository;
  late final ScanRepository scanRepository;
  late final SourceAudioFilesRepository sourceAudioFilesRepository;
  late final AudioFileMetadataRepository audioFileMetadataRepository;
  late final TrackMetadataRepository trackMetadataRepository;
  late final ArtistRepository artistRepository;
  late final AlbumRepository albumRepository;
  late final TagRepository tagRepository;
  late final PlaylistRepository playlistRepository;

  late final MediaLibrary mediaLibrary;
  late final SourceManagement? sourceManagement;

  bool _isDisposed = false;

  /// Releases the database connection owned by this dependency container.
  Future<void> dispose() async {
    if (_isDisposed) {
      return;
    }

    _isDisposed = true;
    await database.close();
  }
}
