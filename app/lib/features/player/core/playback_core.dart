import 'dart:async';

import '../domain/playback_queue.dart';
import '../domain/playback_status.dart';
import 'audio_backend.dart';

/// Управляющий слой воспроизведения LMP.
class PlaybackCore {
  final AudioBackend _backend;
  final PlaybackQueue _queue = PlaybackQueue();

  final StreamController<PlaybackStatus> _statusController =
      StreamController<PlaybackStatus>.broadcast();

  StreamSubscription<PlaybackStatus>? _statusSubscription;

  PlaybackStatus _status = PlaybackStatus.idle;

  QueueTrack? _preparedTrack;
  QueueTrack? _pendingTrack;
  QueueEntry? _pendingQueueEntry;
  QueueTrack? _currentTrack;

  bool _isSwitchingToQueueTrack = false;
  bool _queueStartSawNonPlaying = false;
  bool _queuePlaybackRequested = false;

  /// Пользователь явно поставил воспроизведение на паузу.
  bool _userPaused = false;

  int _operationGeneration = 0;

  PlaybackCore({required AudioBackend backend}) : _backend = backend {
    _statusSubscription = _backend.playbackStatusStream.listen((status) {
      _status = status;

      if (_pendingQueueEntry != null) {
        if (status != PlaybackStatus.playing) {
          _queueStartSawNonPlaying = true;
        } else if (_queueStartSawNonPlaying && _queuePlaybackRequested) {
          _confirmPlaybackStarted();
        }
      } else if (status == PlaybackStatus.playing && _pendingTrack != null) {
        _confirmPlaybackStarted();
      }

      _statusController.add(status);
    });
  }

  PlaybackStatus get status => _status;

  Stream<PlaybackStatus> get statusStream => _statusController.stream;

  Stream<Duration> get positionStream => _backend.positionStream;

  Stream<Duration?> get durationStream => _backend.durationStream;

  QueueTrack? get currentTrack => _currentTrack;

  List<QueueEntry> get queueEntries => _queue.entries;

  bool get hasPreparedTrack => _preparedTrack != null;

  List<QueueEntry> addToQueue(Iterable<QueueTrack> tracks) {
    return _queue.addAll(tracks);
  }

  List<QueueEntry> addNext(Iterable<QueueTrack> tracks) {
    return _queue.insertNext(tracks);
  }

  Future<void> loadTrack(String path) async {
    _operationGeneration++;

    _pendingQueueEntry = null;
    _pendingTrack = null;
    _queueStartSawNonPlaying = false;
    _queuePlaybackRequested = false;

    await _backend.loadFile(path);

    final displayName = path.split(RegExp(r'[\\/]')).last;

    final track = QueueTrack(filePath: path, displayName: displayName);

    _preparedTrack = track;
    _currentTrack = track;
  }

  Future<void> play() async {
    _userPaused = false;

    if (_pendingQueueEntry != null) {
      // Трек из очереди уже загружен.
      // Ждём подтверждения начала воспроизведения,
      // прежде чем удалять его из очереди.
      _queuePlaybackRequested = true;
      _requestPlayback(_operationGeneration);
      return;
    }

    final track = _preparedTrack;

    if (track == null) return;

    _pendingTrack = track;
    _requestPlayback(_operationGeneration);
  }

  Future<void> pause() async {
    _userPaused = true;
    await _backend.pause();
  }

  Future<void> stop() async {
    _operationGeneration++;

    _userPaused = false;

    _pendingQueueEntry = null;
    _pendingTrack = null;
    _queueStartSawNonPlaying = false;
    _queuePlaybackRequested = false;

    await _backend.stop();
  }

  Future<bool> playNext() async {
    if (_isSwitchingToQueueTrack) {
      return false;
    }

    // Если трек уже загружен, но ещё не запущен,
    // повторное Next может пропустить его.
    if (_pendingQueueEntry != null) {
      // Если запуск уже запрошен, не прерываем его
      // повторным нажатием до подтверждения playing.
      if (_queuePlaybackRequested) {
        return false;
      }

      final entries = _queue.entries;
      final pendingIndex = entries.indexWhere(
        (entry) => entry.id == _pendingQueueEntry!.id,
      );

      // Если следующего элемента нет, сохраняем
      // текущий загруженный трек для последующего Play.
      if (pendingIndex == -1 || pendingIndex + 1 >= entries.length) {
        return false;
      }

      // Предыдущий загруженный трек пропускается.
      _queue.removeById(_pendingQueueEntry!.id);

      _pendingQueueEntry = null;
      _pendingTrack = null;
      _queueStartSawNonPlaying = false;
      _queuePlaybackRequested = false;
    }

    final entry = _queue.nextEntry;

    if (entry == null) {
      return false;
    }

    final shouldStartImmediately = !_userPaused;

    _isSwitchingToQueueTrack = true;
    final operation = ++_operationGeneration;

    _pendingQueueEntry = entry;
    _pendingTrack = entry.track;
    _queueStartSawNonPlaying = false;
    _queuePlaybackRequested = false;

    try {
      await _backend.stop();

      if (operation != _operationGeneration) {
        return false;
      }

      _queueStartSawNonPlaying = true;

      await _backend.loadFile(entry.track.filePath);

      if (operation != _operationGeneration) {
        return false;
      }

      _preparedTrack = entry.track;
      _currentTrack = entry.track;

      if (shouldStartImmediately) {
        _queuePlaybackRequested = true;
        _requestPlayback(operation);
      }

      return true;
    } catch (_) {
      if (operation == _operationGeneration) {
        _pendingQueueEntry = null;
        _pendingTrack = null;
        _queueStartSawNonPlaying = false;
        _queuePlaybackRequested = false;
      }

      rethrow;
    } finally {
      _isSwitchingToQueueTrack = false;
    }
  }

  void _requestPlayback(int operation) {
    unawaited(_playAndHandleError(operation));
  }

  Future<void> _playAndHandleError(int operation) async {
    try {
      await _backend.play();
    } catch (_) {
      if (operation != _operationGeneration) return;

      _pendingQueueEntry = null;
      _pendingTrack = null;
      _queueStartSawNonPlaying = false;
      _queuePlaybackRequested = false;
    }
  }

  void _confirmPlaybackStarted() {
    final pendingEntry = _pendingQueueEntry;

    if (pendingEntry != null) {
      _queue.removeById(pendingEntry.id);
    }

    if (_pendingTrack != null) {
      _currentTrack = _pendingTrack;
    }

    _pendingQueueEntry = null;
    _pendingTrack = null;
    _queueStartSawNonPlaying = false;
    _queuePlaybackRequested = false;
  }

  Future<void> dispose() async {
    await _statusSubscription?.cancel();
    await _statusController.close();
  }
}
