import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/playback_core.dart';
import '../data/audio_metadata_service.dart';
import '../data/file_selection_service.dart';
import '../data/playback_service.dart';
import '../domain/playback_status.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  final FileSelectionService _fileSelectionService = FileSelectionService();
  final AudioMetadataService _metadataService = AudioMetadataService();

  late final PlaybackService _playbackService;
  late final PlaybackCore _playbackCore;

  SelectedAudioFile? _selectedFile;
  AudioTrackMetadata? _metadata;

  String? _errorMessage;
  bool _isSelecting = false;

  @override
  void initState() {
    super.initState();

    _playbackService = PlaybackService();
    _playbackCore = PlaybackCore(backend: _playbackService);
  }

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
          _metadata = null;
        });

        await _playbackCore.loadTrack(file.path);

        if (!mounted) return;

        final metadata = await _metadataService.readMetadata(file.path);

        if (!mounted) return;

        setState(() {
          _metadata = metadata;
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

  Future<void> _runPlaybackAction(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Ошибка воспроизведения: $error';
      });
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

  String _formatDuration(Duration? duration) {
    if (duration == null) return '--:--';

    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;

    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  Widget _metadataRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(color: Colors.white70)),
          ),
          Expanded(
            child: Text(value == null || value.isEmpty ? 'Неизвестно' : value),
          ),
        ],
      ),
    );
  }

  Widget _buildCover() {
    final coverBytes = _metadata?.coverBytes;

    return Container(
      width: 240,
      height: 240,
      decoration: BoxDecoration(
        color: const Color(0xFF252530),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: coverBytes != null && coverBytes.isNotEmpty
          ? Image.memory(
              coverBytes,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    size: 64,
                    color: Colors.white54,
                  ),
                );
              },
            )
          : const Center(
              child: Icon(
                Icons.album_outlined,
                size: 80,
                color: Colors.white38,
              ),
            ),
    );
  }

  Widget _buildPlaybackControls() {
    return StreamBuilder<PlaybackStatus>(
      stream: _playbackCore.statusStream,
      initialData: _playbackCore.status,
      builder: (context, snapshot) {
        final status = snapshot.data ?? PlaybackStatus.idle;
        final isPlaying = status == PlaybackStatus.playing;

        final isBuffering =
            status == PlaybackStatus.loading ||
            status == PlaybackStatus.buffering;

        final hasFile = _selectedFile != null;

        return Column(
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: isBuffering
                  ? const Center(child: CircularProgressIndicator())
                  : IconButton.filled(
                      onPressed: !hasFile || _isSelecting
                          ? null
                          : () {
                              if (isPlaying) {
                                _runPlaybackAction(_playbackCore.pause);
                              } else {
                                _runPlaybackAction(_playbackCore.play);
                              }
                            },
                      icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                      iconSize: 36,
                      tooltip: isPlaying ? 'Пауза' : 'Воспроизвести',
                    ),
            ),
            const SizedBox(height: 12),
            StreamBuilder<Duration>(
              stream: _playbackCore.positionStream,
              initialData: Duration.zero,
              builder: (context, positionSnapshot) {
                return StreamBuilder<Duration?>(
                  stream: _playbackCore.durationStream,
                  builder: (context, durationSnapshot) {
                    final position = positionSnapshot.data ?? Duration.zero;
                    final duration = durationSnapshot.data;

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_formatDuration(position)),
                        Text(_formatDuration(duration)),
                      ],
                    );
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    unawaited(_playbackCore.dispose());
    unawaited(_playbackService.dispose());
    super.dispose();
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
            child: SingleChildScrollView(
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
                      _isSelecting ? 'Загрузка файла...' : 'Открыть аудиофайл',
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
                              'Информация о файле',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            _metadataRow('Файл', _selectedFile!.name),
                            _metadataRow('Формат', _selectedFile!.extension),
                            _metadataRow(
                              'Размер',
                              _formatSize(_selectedFile!.sizeBytes),
                            ),
                            _metadataRow('Путь', _selectedFile!.path),
                            if (_metadata != null) ...[
                              const Divider(height: 24),
                              Center(child: _buildCover()),
                              const Divider(height: 24),
                              Text(
                                'Музыкальные метаданные',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 12),
                              _metadataRow('Название', _metadata!.title),
                              _metadataRow('Исполнитель', _metadata!.artist),
                              _metadataRow('Альбом', _metadata!.album),
                              _metadataRow(
                                'Длительность',
                                _metadata!.formattedDuration,
                              ),
                              _metadataRow(
                                'Битрейт',
                                _metadata!.bitrate == null
                                    ? null
                                    : '${(_metadata!.bitrate! / 1000).round()} кбит/с',
                              ),
                              _metadataRow(
                                'Частота',
                                _metadata!.sampleRate == null
                                    ? null
                                    : '${_metadata!.sampleRate} Гц',
                              ),
                              _metadataRow(
                                'Номер трека',
                                _metadata!.trackNumber?.toString(),
                              ),
                              _metadataRow('Год', _metadata!.year?.toString()),
                              const Divider(height: 24),
                              Text(
                                'Воспроизведение',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 12),
                              _buildPlaybackControls(),
                            ],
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
      ),
    );
  }
}
