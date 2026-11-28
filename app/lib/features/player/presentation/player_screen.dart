import 'package:material_ui/material_ui.dart';

import '../data/file_selection_service.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  final FileSelectionService _fileSelectionService = FileSelectionService();

  SelectedAudioFile? _selectedFile;
  String? _errorMessage;
  bool _isSelecting = false;

  Future<void> _selectFile() async {
    setState(() {
      _isSelecting = true;
      _errorMessage = null;
    });

    try {
      final file = await _fileSelectionService.selectAudioFile();

      if (!mounted) return;

      if (file != null) {
        setState(() {
          _selectedFile = file;
        });
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Не удалось открыть файл: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSelecting = false;
        });
      }
    }
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes Б';
    }

    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} КБ';
    }

    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} МБ';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [Icon(Icons.graphic_eq), SizedBox(width: 10), Text('LMP')],
        ),
        backgroundColor: const Color(0xFF18181F),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.library_music_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 20),
                Text(
                  'Local Music Player',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: _isSelecting ? null : _selectFile,
                  icon: const Icon(Icons.folder_open),
                  label: Text(
                    _isSelecting ? 'Открытие...' : 'Открыть аудиофайл',
                  ),
                ),
                if (_selectedFile != null) ...[
                  const SizedBox(height: 28),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Выбранный файл',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          Text('Название: ${_selectedFile!.name}'),
                          Text('Формат: ${_selectedFile!.extension}'),
                          Text(
                            'Размер: ${_formatSize(_selectedFile!.sizeBytes)}',
                          ),
                          const SizedBox(height: 8),
                          SelectableText(
                            'Путь: ${_selectedFile!.path}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
