import 'package:material_ui/material_ui.dart';

import '../features/media_library/data/default_audio_file_inspector.dart';
import '../features/media_library/data/audio_metadata_service.dart';
import 'audio_file_preparation_service.dart';
import '../features/player/presentation/player_screen.dart';

class LmpApp extends StatefulWidget {
  const LmpApp({super.key});

  @override
  State<LmpApp> createState() => _LmpAppState();
}

class _LmpAppState extends State<LmpApp> {
  late final AudioFilePreparationService _filePreparationService =
      AudioFilePreparationService(
        inspector: DefaultAudioFileInspector(),
        metadataReader: AudioMetadataService(),
      );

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
      home: PlayerScreen(filePreparationService: _filePreparationService),
    );
  }
}
