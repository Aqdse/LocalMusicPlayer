import 'dart:async';
import 'dart:developer' as developer;
import 'dart:math';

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
import '../core/database/contracts/track_audio_file_preference_repository.dart';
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
import '../core/database/repositories/drift_track_audio_file_preference_repository.dart';
import '../core/database/repositories/drift_track_repository.dart';
import '../features/media_library/core/audio_file_processor.dart';
import '../features/media_library/data/default_media_library.dart';
import '../features/media_library/data/default_source_management.dart';
import '../features/media_library/data/default_track_identity_resolver.dart';
import '../features/media_library/domain/media_library.dart';
import '../features/media_library/domain/source_management.dart';
import '../features/media_library/scanner/default_media_library_scanner.dart';
import '../features/media_library/scanner/media_library_scanner.dart';
import '../features/media_library/scanner/scan_request.dart';
import '../features/media_library/scanner/scan_progress.dart';
import '../features/media_library/scanner/scan_diagnostic_log.dart';
import '../features/media_library/scanner/scan_session.dart';
import '../features/media_library/scanner/scan_source_access_validator.dart';
import '../features/media_library/scanner/scan_work_scheduler.dart';
import '../features/media_library/scanner/scan_launch_coordinator.dart';
import '../features/media_library/scanner/periodic_full_reconciliation_scheduler.dart';

/// Creates and owns the application's Database and Media Library dependencies.
///
/// Startup recovery is explicit: callers must await [initialize] before
/// starting or resuming scans. Disposal stops active sessions before closing
/// the Database so no Scanner task can outlive its persistence dependency.
class AppDependencies {
  AppDependencies({
    AppDatabase? database,
    StorageService? storageService,
    AudioFileProcessor? audioFileProcessor,
    String Function()? createId,
    int Function()? nowUtcMilliseconds,
    Future<ScanDiagnosticLog> Function({required String scanId, required String sourceId, required ScanMode mode})? diagnosticLogFactory,
    ScanWorkScheduler? scanWorkScheduler,
    bool Function()? isPlaybackCritical,
  }) : database = database ?? AppDatabase(),
       storageService = storageService {
    final db = this.database;
    final idProvider = createId ?? _createUuidV4;
    final clock = nowUtcMilliseconds ??
        (() => DateTime.now().toUtc().millisecondsSinceEpoch);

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
    trackAudioFilePreferenceRepository =
        DriftTrackAudioFilePreferenceRepository(
          db.trackAudioFilePreferencesDao,
        );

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

    if (storageService != null && audioFileProcessor != null) {
      final scanner = DefaultMediaLibraryScanner(
        storageService: storageService,
        audioFileProcessor: audioFileProcessor,
        scanRepository: scanRepository,
        sourceAudioFilesRepository: sourceAudioFilesRepository,
        audioFileLocationRepository: audioFileLocationRepository,
        audioFileRepository: audioFileRepository,
        audioFileMetadataRepository: audioFileMetadataRepository,
        audioFileRegistrationRepository: audioFileRegistrationRepository,
        trackIdentityResolver: DefaultTrackIdentityResolver(
          createId: idProvider,
        ),
        sourceAccessValidator: ScanSourceAccessValidator(
          musicSourceRepository: musicSourceRepository,
          storageAccess: storageService.access,
        ),
        createId: idProvider,
        nowUtcMilliseconds: clock,
        diagnosticLogFactory: diagnosticLogFactory,
        workScheduler: scanWorkScheduler,
      );
      mediaLibraryScanner = _ManagedMediaLibraryScanner(
        scanner,
        isReady: () => _isInitialized,
      );
      scanLaunchCoordinator = ScanLaunchCoordinator(
        scanner: mediaLibraryScanner!,
        sourceManagement: sourceManagement!,
        onError: (message, error) => developer.log(
          message,
          name: 'ScanLaunchCoordinator',
          error: error,
        ),
      );
      periodicFullScheduler = PeriodicFullReconciliationScheduler(
        sources: sourceManagement!,
        repository: scanRepository,
        coordinator: scanLaunchCoordinator!,
        nowUtcMilliseconds: clock,
        isPlaybackCritical: isPlaybackCritical ?? () => false,
        onError: (message, error) => developer.log(
          message, name: 'PeriodicFullReconciliation', error: error,
        ),
      );
    }
  }

  static final Random _secureRandom = Random.secure();

  static String _createUuidV4() {
    final bytes = List<int>.generate(
      16,
      (_) => _secureRandom.nextInt(256),
      growable: false,
    );
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final value = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    return '${value.substring(0, 8)}-${value.substring(8, 12)}-'
        '${value.substring(12, 16)}-${value.substring(16, 20)}-'
        '${value.substring(20, 32)}';
  }

  final AppDatabase database;
  final StorageService? storageService;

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
  late final TrackAudioFilePreferenceRepository
  trackAudioFilePreferenceRepository;

  late final MediaLibrary mediaLibrary;
  late final SourceManagement? sourceManagement;
  MediaLibraryScanner? mediaLibraryScanner;
  ScanLaunchCoordinator? scanLaunchCoordinator;
  PeriodicFullReconciliationScheduler? periodicFullScheduler;

  Future<void>? _initialization;
  bool _isInitialized = false;
  bool _isDisposed = false;

  /// Recovers interrupted runs exactly once before Scanner actions are allowed.
  ///
  /// This runs on every platform, even when that platform has no Scanner
  /// adapter yet, because interrupted ScanRuns are persisted application data.
  Future<void> initialize() {
    if (_isDisposed) {
      return Future<void>.error(
        StateError('AppDependencies has already been disposed.'),
      );
    }
    return _initialization ??= _recoverInterruptedRuns();
  }

  Future<void> _recoverInterruptedRuns() async {
    await scanRepository.recoverInterruptedRuns(
      updatedAt: DateTime.now().toUtc().millisecondsSinceEpoch,
    );
    _isInitialized = true;
    if (_isDisposed) return;
    await scanLaunchCoordinator?.startEligibleSources();
    if (!_isDisposed) periodicFullScheduler?.start();
  }

  /// Stops active scans and waits for their safe persistence boundary before
  /// releasing the Database connection.
  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    try {
      final initialization = _initialization;
      if (initialization != null) {
        try {
          await initialization;
        } catch (_) {
          // A failed startup recovery must not prevent resource cleanup.
        }
      }
      await periodicFullScheduler?.dispose();
      await scanLaunchCoordinator?.dispose();
      await (mediaLibraryScanner as _ManagedMediaLibraryScanner?)?.dispose();
    } finally {
      await database.close();
    }
  }
}

/// App Core lifecycle guard around the feature-owned Scanner implementation.
final class _ManagedMediaLibraryScanner implements MediaLibraryScanner {
  _ManagedMediaLibraryScanner(this._delegate, {required this.isReady});

  final MediaLibraryScanner _delegate;
  final bool Function() isReady;
  final Map<String, ScanSession> _activeSessions = <String, ScanSession>{};
  final Set<Future<ScanSession>> _pendingResumes = <Future<ScanSession>>{};
  bool _isDisposing = false;

  void _ensureCanStart() {
    if (_isDisposing) {
      throw StateError('The application is shutting down.');
    }
    if (!isReady()) {
      throw StateError(
        'AppDependencies.initialize() must complete before scanning.',
      );
    }
  }

  void _track(ScanSession session) {
    _activeSessions[session.scanId] = session;
    unawaited(
      session.result.then<void>(
        (_) => _activeSessions.remove(session.scanId),
        onError: (Object _, StackTrace _) {
          _activeSessions.remove(session.scanId);
        },
      ),
    );
  }

  @override
  ScanSession start(ScanRequest request) {
    _ensureCanStart();
    final session = _delegate.start(request);
    _track(session);
    return session;
  }

  @override
  Future<List<ScanProgress>> getPausedRunsForSource(String sourceId) {
    _ensureCanStart();
    return _delegate.getPausedRunsForSource(sourceId);
  }

  @override
  Future<ScanSession> resume(String scanId) async {
    _ensureCanStart();
    final pending = _resume(scanId);
    _pendingResumes.add(pending);
    try {
      return await pending;
    } finally {
      _pendingResumes.remove(pending);
    }
  }

  Future<ScanSession> _resume(String scanId) async {
    final session = await _delegate.resume(scanId);
    _track(session);
    if (_isDisposing) {
      await session.cancel();
    }
    return session;
  }

  Future<void> dispose() async {
    _isDisposing = true;
    if (_pendingResumes.isNotEmpty) {
      await Future.wait(
        _pendingResumes.map((pending) async {
          try {
            await pending;
          } catch (_) {
            // A resume that failed before creating a session has no work to stop.
          }
        }),
      );
    }
    final sessions = _activeSessions.values.toList(growable: false);
    await Future.wait(
      sessions.map((session) async {
        try {
          await session.cancel();
          await session.result;
        } catch (_) {
          // A failed session is already stopped; Database close must proceed.
        }
      }),
    );
    if (_delegate is DefaultMediaLibraryScanner) {
      await (_delegate as DefaultMediaLibraryScanner).dispose();
    }
  }
}
