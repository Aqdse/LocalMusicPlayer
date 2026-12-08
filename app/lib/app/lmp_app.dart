import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../core/storage/windows/windows_storage_service.dart';
import '../features/media_library/data/default_audio_file_inspector.dart';
import '../features/media_library/data/audio_metadata_service.dart';
import '../features/player/core/playback_core.dart';
import '../features/player/data/file_selection_service.dart';
import '../features/player/data/playback_service.dart';
import '../features/player/presentation/player_screen.dart';
import 'app_dependencies.dart';
import 'audio_file_preparation_service.dart';

class LmpApp extends StatefulWidget {
  const LmpApp({super.key});

  @override
  State<LmpApp> createState() => _LmpAppState();
}

class _LmpAppState extends State<LmpApp> {
  final AppDependencies _appDependencies = AppDependencies(
    storageService: Platform.isWindows ? WindowsStorageService() : null,
  );

  late final AudioFilePreparationService _filePreparationService =
      AudioFilePreparationService(
        inspector: DefaultAudioFileInspector(),
        metadataReader: AudioMetadataService(),
      );

  late final PlaybackCore _playbackCore = PlaybackCore(
    backend: PlaybackService(),
    backendFactory: () => PlaybackService(),
  );

  late final FileSelectionService _fileSelectionService =
      FileSelectionService();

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
      home: PlayerScreen(
        filePreparationService: _filePreparationService,
        playbackCore: _playbackCore,
        fileSelectionService: _fileSelectionService,
      ),
    );
  }
}
