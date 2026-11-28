import 'package:material_ui/material_ui.dart';

import '../features/player/presentation/player_screen.dart';

class LmpApp extends StatelessWidget {
  const LmpApp({super.key});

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
      home: const PlayerScreen(),
    );
  }
}
