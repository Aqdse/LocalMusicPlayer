
import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../app/audio_file_preparation_service.dart';
import '../../media_library/domain/audio_file_properties.dart';
import '../../media_library/domain/audio_track_metadata.dart';
import '../core/playback_core.dart';
import '../data/file_selection_service.dart';
import 'player_screen_controller.dart';
import '../domain/playback_queue.dart';
import '../domain/playback_status.dart';

class PlayerScreen extends StatefulWidget {
  final AudioFilePreparationService filePreparationService;
  final PlaybackCore playbackCore;
  final FileSelectionService fileSelectionService;
  final PlayerScreenController controller;

  const PlayerScreen({
    super.key,
    required this.filePreparationService,
    required this.playbackCore,
    required this.fileSelectionService,
    required this.controller,
  });

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  FileSelectionService get _fileSelectionService =>
    widget.fileSelectionService;

  AudioFilePreparationService get _filePreparationService =>
      widget.filePreparationService;

  PlaybackCore get _playbackCore => widget.playbackCore;

  StreamSubscription<PlaybackStatus>? _statusSubscription;

  SelectedAudioFile? _selectedFile;
  AudioTrackMetadata? _metadata;
  AudioFileProperties? _fileProperties;

  String? _errorMessage;

  bool _isSelecting = false;
  bool _isAddingToQueue = false;
  bool _isSwitchingTrack = false;

  int _displayUpdateGeneration = 0;

  double _volume = 1.0;
  Duration? _pendingSeekPosition;

  @override
  void initState() {
    super.initState();

    widget.controller.attach(
      (file) => _loadSelectedFile(file, autoPlay: true),
    );

    _statusSubscription = _playbackCore.statusStream.listen((status) {
      if (status == PlaybackStatus.playing || status == PlaybackStatus.paused) {
        _updateDisplayedTrack();
      }
    });
  }

  Future<void> _selectFile() async {
    setState(() {
      _isSelecting = true;
      _errorMessage = null;
    });

    try {
      final file = await _fileSelectionService.selectAudioFile();
      if (!mounted || file == null) return;
      await _loadSelectedFile(file);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Не удалось открыть файл: $error';
      });
    } finally {
      if (mounted) {
        setState(() => _isSelecting = false);
      }
    }
  }

  Future<void> _loadSelectedFile(
    SelectedAudioFile file, {
    bool autoPlay = false,
  }) async {
    setState(() {
      _isSelecting = true;
      _errorMessage = null;
      _selectedFile = file;
      _metadata = null;
      _fileProperties = null;
      _pendingSeekPosition = null;
    });

    final generation = ++_displayUpdateGeneration;

    try {
      await _playbackCore.loadTrack(file.path);

      if (!mounted || generation != _displayUpdateGeneration) return;

      final preparationOperation = _filePreparationService.beginOperation();
      final playbackOperationId = _playbackCore.operationId;
      final prepared = await _filePreparationService.prepare(
        file.path,
        operation: preparationOperation,
      );

      if (!mounted ||
          generation != _displayUpdateGeneration ||
          !_filePreparationService.isCurrent(prepared)) {
        return;
      }

      _playbackCore.updateKnownDuration(
        prepared.duration,
        trackPath: file.path,
        operationId: playbackOperationId,
      );

      setState(() {
        _metadata = prepared.metadata;
        _fileProperties = prepared.fileProperties;
      });

      if (autoPlay) {
        await _playbackCore.play();
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Не удалось открыть файл: $error';
        });
      }
      rethrow;
    } finally {
      if (mounted) {
        setState(() => _isSelecting = false);
      }
    }
  }

  Future<void> _addFilesToQueue() async {
    setState(() {
      _isAddingToQueue = true;
      _errorMessage = null;
    });

    try {
      final files = await _fileSelectionService.selectAudioFiles();

      if (!mounted) return;

      if (files.isNotEmpty) {
        final tracks = files.map(
          (file) => QueueTrack(filePath: file.path, displayName: file.name),
        );

        final addedEntries = _playbackCore.addToQueue(tracks);

        setState(() {});

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Добавлено в очередь: ${addedEntries.length}'),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Не удалось добавить файлы в очередь: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isAddingToQueue = false;
        });
      }
    }
  }

  Future<void> _playNext() async {
    setState(() {
      _isSwitchingTrack = true;
      _errorMessage = null;
    });

    try {
      final loaded = await _playbackCore.playNext();

      if (!mounted) return;

      if (loaded) {
        // Обновляем отображаемый трек сразу после загрузки.
        // Не ждём начала воспроизведения: пользователь
        // мог нажать Next, находясь на паузе.
        await _updateDisplayedTrack();

        if (!mounted) return;

        setState(() {
          _errorMessage = null;
          _pendingSeekPosition = null;
        });
      } else {
        setState(() {
          _errorMessage = _playbackCore.queueEntries.isEmpty
              ? 'Очередь пуста'
              : 'Следующего трека в очереди нет';
        });
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Не удалось загрузить следующий трек: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSwitchingTrack = false;
        });
      }
    }
  }

  Future<void> _updateDisplayedTrack() async {
    final track = _playbackCore.currentTrack;

    if (track == null || track.filePath == _selectedFile?.path) {
      return;
    }

    final generation = ++_displayUpdateGeneration;

    try {
      final preparationOperation = _filePreparationService.beginOperation();
      final file = File(track.filePath);
      final size = await file.length();

      if (!mounted || generation != _displayUpdateGeneration) return;

      final extension = track.displayName.contains('.')
          ? track.displayName.split('.').last.toLowerCase()
          : '';

      final selectedFile = SelectedAudioFile(
        name: track.displayName,
        path: track.filePath,
        extension: extension,
        sizeBytes: size,
      );

      setState(() {
        _selectedFile = selectedFile;
        _metadata = null;
        _fileProperties = null;
        _pendingSeekPosition = null;
      });

      final playbackOperationId = _playbackCore.operationId;
      final prepared = await _filePreparationService.prepare(
        track.filePath,
        operation: preparationOperation,
      );

      if (!mounted ||
          generation != _displayUpdateGeneration ||
          !_filePreparationService.isCurrent(prepared)) {
        return;
      }

      _playbackCore.updateKnownDuration(
        prepared.duration,
        trackPath: track.filePath,
        operationId: playbackOperationId,
      );

      setState(() {
        _metadata = prepared.metadata;
        _fileProperties = prepared.fileProperties;
      });
    } catch (error) {
      if (!mounted || generation != _displayUpdateGeneration) return;

      setState(() {
        _errorMessage = 'Не удалось обновить информацию о треке: $error';
      });
    }
  }

  Future<void> _runPlaybackAction(Future<void> Function() action) async {
    if (_errorMessage != null) {
      setState(() {
        _errorMessage = null;
      });
    }

    try {
      await action();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Ошибка воспроизведения: $error';
      });
    }
  }

  Future<void> _seekTo(Duration position) async {
    setState(() {
      _pendingSeekPosition = position;
    });

    try {
      await _playbackCore.seek(position);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Не удалось перемотать трек: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _pendingSeekPosition = null;
        });
      }
    }
  }

  Future<void> _setVolume(double volume) async {
    try {
      await _playbackCore.setVolume(volume);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Не удалось изменить громкость: $error';
      });
    }
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes Б';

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

  Widget _buildTrackInfo() {
    final file = _selectedFile;

    if (file == null) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Текущий файл',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Center(child: _buildCover()),
            const SizedBox(height: 16),
            _metadataRow('Файл', file.name),
            _metadataRow('Формат', file.extension),
            _metadataRow('Размер', _formatSize(file.sizeBytes)),
            _metadataRow('Путь', file.path),
            if (_metadata != null) ...[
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
                'Номер трека',
                _metadata!.trackNumber?.toString(),
              ),
              _metadataRow('Год', _metadata!.year?.toString()),
            ],
            if (_fileProperties != null) ...[
              const Divider(height: 24),
              Text(
                'Технические характеристики',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              _metadataRow(
                'Длительность',
                _formatDuration(_fileProperties!.duration),
              ),
              _metadataRow(
                'Битрейт',
                _fileProperties!.bitrate == null
                    ? null
                    : '${(_fileProperties!.bitrate! / 1000).round()} кбит/с',
              ),
              _metadataRow(
                'Частота',
                _fileProperties!.sampleRate == null
                    ? null
                    : '${_fileProperties!.sampleRate} Гц',
              ),
            ],
          ],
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

        final hasFile = _selectedFile != null || _playbackCore.hasPreparedTrack;
        final hasQueue = _playbackCore.queueEntries.isNotEmpty;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'Воспроизведение',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: null,
                      icon: const Icon(Icons.skip_previous),
                      iconSize: 36,
                      tooltip: 'Предыдущий трек (пока не реализован)',
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 64,
                      height: 64,
                      child: isBuffering
                          ? const Center(child: CircularProgressIndicator())
                          : IconButton.filled(
                              onPressed:
                                  !hasFile || _isSelecting || _isSwitchingTrack
                                  ? null
                                  : () {
                                      if (isPlaying) {
                                        _runPlaybackAction(_playbackCore.pause);
                                      } else {
                                        _runPlaybackAction(_playbackCore.play);
                                      }
                                    },
                              icon: Icon(
                                isPlaying ? Icons.pause : Icons.play_arrow,
                              ),
                              iconSize: 36,
                              tooltip: isPlaying ? 'Пауза' : 'Воспроизвести',
                            ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      onPressed: !hasQueue || _isSwitchingTrack
                          ? null
                          : _playNext,
                      icon: const Icon(Icons.skip_next),
                      iconSize: 36,
                      tooltip: 'Следующий трек',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                StreamBuilder<Duration>(
                  stream: _playbackCore.positionStream,
                  initialData: Duration.zero,
                  builder: (context, positionSnapshot) {
                    return StreamBuilder<Duration?>(
                      stream: _playbackCore.durationStream,
                      builder: (context, durationSnapshot) {
                        final position =
                            positionSnapshot.data ?? Duration.zero;
                        final duration = durationSnapshot.data;
                        final maxMilliseconds =
                            duration?.inMilliseconds ?? 0;

                        final displayedPosition =
                            _pendingSeekPosition ?? position;

                        final sliderValue = maxMilliseconds > 0
                            ? displayedPosition.inMilliseconds
                                .clamp(0, maxMilliseconds)
                                .toDouble()
                            : 0.0;

                        final canSeek = hasFile && maxMilliseconds > 0;

                        return Column(
                          children: [
                            Slider(
                              value: sliderValue,
                              min: 0,
                              max: maxMilliseconds > 0
                                  ? maxMilliseconds.toDouble()
                                  : 1.0,
                              onChanged: !canSeek
                                  ? null
                                  : (value) {
                                      setState(() {
                                        _pendingSeekPosition = Duration(
                                          milliseconds: value.round(),
                                        );
                                      });
                                    },
                              onChangeEnd: !canSeek
                                  ? null
                                  : (value) {
                                      _seekTo(
                                        Duration(
                                          milliseconds: value.round(),
                                        ),
                                      );
                                    },
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(_formatDuration(displayedPosition)),
                                Text(_formatDuration(duration)),
                              ],
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Icon(Icons.volume_down),
                    Expanded(
                      child: Slider(
                        value: _volume,
                        min: 0,
                        max: 1,
                        divisions: 100,
                        label: '${(_volume * 100).round()}%',
                        onChanged: (value) {
                          setState(() {
                            _volume = value;
                          });
                        },
                        onChangeEnd: _setVolume,
                      ),
                    ),
                    const Icon(Icons.volume_up),
                    SizedBox(
                      width: 42,
                      child: Text(
                        '${(_volume * 100).round()}%',
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQueue() {
    return StreamBuilder<PlaybackStatus>(
      stream: _playbackCore.statusStream,
      initialData: _playbackCore.status,
      builder: (context, snapshot) {
        final entries = _playbackCore.queueEntries;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Очередь воспроизведения',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Text('${entries.length}'),
                  ],
                ),
                const SizedBox(height: 12),
                if (entries.isEmpty)
                  const Text(
                    'Очередь пуста',
                    style: TextStyle(color: Colors.white54),
                  )
                else
                  ...entries.asMap().entries.map((item) {
                    final entry = item.value;

                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Text('${item.key + 1}'),
                      title: Text(
                        entry.track.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    widget.controller.detach();
    unawaited(_statusSubscription?.cancel());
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
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _isAddingToQueue ? null : _addFilesToQueue,
                    icon: const Icon(Icons.playlist_add),
                    label: Text(
                      _isAddingToQueue
                          ? 'Добавление файлов...'
                          : 'Добавить в очередь',
                    ),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _buildTrackInfo(),
                  _buildPlaybackControls(),
                  _buildQueue(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
