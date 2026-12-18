import 'package:material_ui/material_ui.dart';

import '../features/media_library/domain/media_library.dart';
import '../features/media_library/domain/media_library_models.dart';
import '../features/media_library/domain/source_management.dart';
import '../features/media_library/presentation/library_screen.dart';
import '../features/media_library/presentation/source_management_screen.dart';
import '../features/media_library/scanner/media_library_scanner.dart';
import '../features/media_library/scanner/scan_launch_coordinator.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.initialization,
    required this.sourceManagement,
    required this.scanner,
    this.scanLaunchCoordinator,
    required this.mediaLibrary,
    required this.playerScreen,
    this.onTrackSelected,
  });

  final Future<void> initialization;
  final SourceManagement? sourceManagement;
  final MediaLibrary? mediaLibrary;
  final MediaLibraryScanner? scanner;
  final ScanLaunchCoordinator? scanLaunchCoordinator;
  final Widget playerScreen;
  final Future<void> Function(MediaLibraryTrack track)? onTrackSelected;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: widget.initialization,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'Не удалось инициализировать приложение: ' +
                      snapshot.error.toString(),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        final pages = <Widget>[
          SourceManagementScreen(
            sourceManagement: widget.sourceManagement,
            scanner: widget.scanner,
            scanLaunchCoordinator: widget.scanLaunchCoordinator,
          ),
          LibraryScreen(
            mediaLibrary: widget.mediaLibrary,
            onTrackSelected: widget.onTrackSelected == null
                ? null
                : (track) async {
                    await widget.onTrackSelected!(track);
                    if (mounted) {
                      setState(() => _selectedIndex = 2);
                    }
                  },
          ),
          widget.playerScreen,
        ];

        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                extended: true,
                selectedIndex: _selectedIndex,
                onDestinationSelected: (index) {
                  setState(() => _selectedIndex = index);
                },
                backgroundColor: const Color(0xFF18181F),
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.folder_open_outlined),
                    selectedIcon: Icon(Icons.folder_open),
                    label: Text('Sources'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.library_music_outlined),
                    selectedIcon: Icon(Icons.library_music),
                    label: Text('Library'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.graphic_eq_outlined),
                    selectedIcon: Icon(Icons.graphic_eq),
                    label: Text('Player'),
                  ),
                ],
              ),
              const VerticalDivider(width: 1, thickness: 1),
              Expanded(
                child: IndexedStack(
                  index: _selectedIndex,
                  children: pages,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
