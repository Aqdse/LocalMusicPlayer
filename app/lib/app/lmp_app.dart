import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../core/storage/windows/windows_storage_service.dart';
import '../features/media_library/domain/media_library_models.dart';
import '../features/player/presentation/player_screen_controller.dart';
import 'track_playback_coordinator.dart';
import '../features/media_library/data/audio_metadata_service.dart';
import '../features/media_library/data/default_audio_file_inspector.dart';
import '../features/media_library/data/windows/windows_audio_file_processor.dart';
import '../features/player/core/playback_core.dart';
import '../features/player/domain/playback_status.dart';
import '../features/media_library/scanner/scan_work_scheduler.dart';
import '../features/player/data/file_selection_service.dart';
import '../features/player/data/playback_service.dart';
import '../features/player/presentation/player_screen.dart';
import '../features/media_library/scanner/scan_diagnostic_log.dart';
import 'app_dependencies.dart';
import 'app_shell.dart';
import 'audio_file_preparation_service.dart';

class LmpApp extends StatefulWidget {
  const LmpApp({super.key, this.dependencies});

  /// Optional dependency injection seam for tests and alternate app hosts.
  ///
  /// When omitted, the application creates its normal platform dependencies.
  final AppDependencies? dependencies;

  @override
  State<LmpApp> createState() => _LmpAppState();
}

class _LmpAppState extends State<LmpApp> {
  late final DefaultAudioFileInspector _audioFileInspector =
      DefaultAudioFileInspector();
  late final AudioMetadataService _audioMetadataService =
      AudioMetadataService();

  late final ScanWorkScheduler _scanWorkScheduler = DefaultScanWorkScheduler(
    isPlaybackCritical: () =>
        _playbackCore.status == PlaybackStatus.loading ||
        _playbackCore.status == PlaybackStatus.buffering,
    playbackResumed: () => _playbackCore.statusStream
        .where((status) =>
            status != PlaybackStatus.loading &&
            status != PlaybackStatus.buffering)
        .map<void>((_) {}),
  );

  late final AppDependencies _appDependencies = widget.dependencies ??
      AppDependencies(
        storageService: Platform.isWindows ? WindowsStorageService() : null,
        audioFileProcessor: Platform.isWindows
            ? WindowsAudioFileProcessor(
                inspector: _audioFileInspector,
                metadataReader: _audioMetadataService,
              )
            : null,
        diagnosticLogFactory: Platform.isWindows
            ? ScanDiagnosticLog.create
            : null,
        scanWorkScheduler: _scanWorkScheduler,
        isPlaybackCritical: () =>
            _playbackCore.status == PlaybackStatus.loading ||
            _playbackCore.status == PlaybackStatus.buffering,
      );

  late final Future<void> _initialization = _appDependencies.initialize();

  late final AudioFilePreparationService _filePreparationService =
      AudioFilePreparationService(
        inspector: _audioFileInspector,
        metadataReader: _audioMetadataService,
      );

  late final PlaybackCore _playbackCore = PlaybackCore(
    backend: PlaybackService(),
    backendFactory: () => PlaybackService(),
  );

  late final FileSelectionService _fileSelectionService =
      FileSelectionService();

  late final PlayerScreenController _playerScreenController =
      PlayerScreenController();

  late final TrackPlaybackCoordinator? _trackPlaybackCoordinator =
      _appDependencies.storageService == null
          ? null
          : TrackPlaybackCoordinator(
              mediaLibrary: _appDependencies.mediaLibrary,
              preferences: _appDependencies.trackAudioFilePreferenceRepository,
              storageAccess: _appDependencies.storageService!.access,
            );

  Future<void> _onLibraryTrackSelected(MediaLibraryTrack track) async {
    final coordinator = _trackPlaybackCoordinator;
    if (coordinator == null) {
      throw StateError(
        'Воспроизведение треков из Library пока недоступно на этой платформе.',
      );
    }

    final selectedFile = await coordinator.resolveTrack(track.trackId);
    await _playerScreenController.loadFile(
      SelectedAudioFile(
        name: selectedFile.name,
        path: selectedFile.locator,
        extension: selectedFile.extension,
        sizeBytes: selectedFile.sizeBytes,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    unawaited(
      _initialization.then<void>(
        (_) {},
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('App Core initialization failed: $error');
        },
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_playbackCore.dispose());
    unawaited(_appDependencies.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Local Music Player',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B7CF6),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF111116),
        useMaterial3: true,
      ),
      home: AppShell(
        initialization: _initialization,
        sourceManagement: _appDependencies.sourceManagement,
        scanner: _appDependencies.mediaLibraryScanner,
        scanLaunchCoordinator: _appDependencies.scanLaunchCoordinator,
        mediaLibrary: _appDependencies.mediaLibrary,
        onTrackSelected: _onLibraryTrackSelected,
        playerScreen: PlayerScreen(
          controller: _playerScreenController,
          filePreparationService: _filePreparationService,
          playbackCore: _playbackCore,
          fileSelectionService: _fileSelectionService,
        ),
      ),
    );
  }
}
