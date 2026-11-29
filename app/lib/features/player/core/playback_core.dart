import 'dart:async';

import '../domain/playback_queue.dart';
import '../domain/playback_status.dart';
import 'audio_backend.dart';

/// Управляющий слой воспроизведения LMP.
///
/// [backendFactory] позволяет создать новый экземпляр аудиобэкенда, если
/// старый завис на нативной операции. Это важно для Windows: Future.timeout
/// прекращает ожидание в Dart, но не отменяет уже выполняющуюся нативную
/// операцию внутри старого backend.
class PlaybackCore {
  AudioBackend _backend;
  final AudioBackendFactory? _backendFactory;
  final Duration _backendLoadTimeout;
  final PlaybackQueue _queue = PlaybackQueue();

  final StreamController<PlaybackStatus> _statusController =
      StreamController<PlaybackStatus>.broadcast();
  final StreamController<Duration> _positionController =
      StreamController<Duration>.broadcast();
  final StreamController<Duration?> _durationController =
      StreamController<Duration?>.broadcast();

  StreamSubscription<PlaybackStatus>? _statusSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;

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
  int _backendGeneration = 0;
  bool _disposed = false;
  bool _hasKnownDurationOverride = false;

  /// Текущая громкость. Диапазон: 0.0–1.0.
  double _volume = 1.0;

  PlaybackCore({
    required AudioBackend backend,
    AudioBackendFactory? backendFactory,
    Duration backendLoadTimeout = const Duration(seconds: 15),
  })  : _backend = backend,
        _backendFactory = backendFactory,
        _backendLoadTimeout = backendLoadTimeout {
    _bindBackend(backend);
  }

  PlaybackStatus get status => _status;

  /// Текущая громкость в диапазоне 0.0–1.0.
  double get volume => _volume;

  Stream<PlaybackStatus> get statusStream => _statusController.stream;

  Stream<Duration> get positionStream => _positionController.stream;

  Stream<Duration?> get durationStream => _durationController.stream;

  /// Идентификатор текущей операции воспроизведения.
  /// Новая загрузка, остановка или переключение трека инвалидирует старые ID.
  int get operationId => _operationGeneration;

  /// Publishes an externally inspected duration only if it still belongs to
  /// the track and playback operation that requested the inspection.
  bool updateKnownDuration(
    Duration? duration, {
    required String trackPath,
    required int operationId,
  }) {
    if (_disposed ||
        duration == null ||
        operationId != _operationGeneration ||
        _currentTrack?.filePath != trackPath) {
      return false;
    }

    _hasKnownDurationOverride = true;
    _durationController.add(duration);
    return true;
  }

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
    final operation = ++_operationGeneration;

    _pendingQueueEntry = null;
    _pendingTrack = null;
    _queueStartSawNonPlaying = false;
    _queuePlaybackRequested = false;

    await _loadFileWithRecovery(path, operation);

    if (operation != _operationGeneration || _disposed) return;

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

  /// Перематывает текущую композицию к указанной позиции.
  /// Отрицательные значения приводятся к началу трека. Ограничение сверху
  /// по фактической длительности выполняет аудиобэкенд.
  Future<void> seek(Duration position) async {
    if (_preparedTrack == null && _currentTrack == null) return;

    final target = position.isNegative ? Duration.zero : position;
    await _backend.seek(target);
  }

  /// Устанавливает громкость. Значение автоматически ограничивается
  /// диапазоном 0.0–1.0. Неконечные значения не принимаются.
  Future<void> setVolume(double volume) async {
    if (!volume.isFinite) {
      throw ArgumentError.value(volume, 'volume', 'Must be a finite number.');
    }

    final normalizedVolume = volume.clamp(0.0, 1.0).toDouble();
    await _backend.setVolume(normalizedVolume);
    _volume = normalizedVolume;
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

      if (operation != _operationGeneration || _disposed) {
        return false;
      }

      _queueStartSawNonPlaying = true;

      await _loadFileWithRecovery(entry.track.filePath, operation);

      if (operation != _operationGeneration || _disposed) {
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

  Future<void> _loadFileWithRecovery(String path, int operation) async {
    _hasKnownDurationOverride = false;
    _durationController.add(null);
    try {
      await _backend.loadFile(path).timeout(_backendLoadTimeout);
    } on TimeoutException {
      if (operation != _operationGeneration || _disposed) {
        return;
      }

      await _replaceBackend();

      if (operation != _operationGeneration || _disposed) {
        return;
      }

      // Новый экземпляр получает одну чистую попытку загрузки того же файла.
      // Если и она зависнет, исключение TimeoutException уйдёт вызывающему
      // коду, а зависший экземпляр останется вне активной сессии.
      await _backend.loadFile(path).timeout(_backendLoadTimeout);
    }
  }

  Future<void> _replaceBackend() async {
    final factory = _backendFactory;

    if (factory == null) {
      throw StateError(
        'Аудиобэкенд завис, но PlaybackCore не получил backendFactory '
        'для создания нового экземпляра.',
      );
    }

    final oldBackend = _backend;
    final oldStatusSubscription = _statusSubscription;
    final oldPositionSubscription = _positionSubscription;
    final oldDurationSubscription = _durationSubscription;

    _backendGeneration++;
    _statusSubscription = null;
    _positionSubscription = null;
    _durationSubscription = null;

    // Не ждём cancel/dispose старого backend: его нативная операция могла
    // зависнуть. Сессия уже инвалидирована поколением выше, поэтому её
    // события больше не попадут в Core.
    unawaited(oldStatusSubscription?.cancel());
    unawaited(oldPositionSubscription?.cancel());
    unawaited(oldDurationSubscription?.cancel());
    unawaited(oldBackend.dispose());

    final newBackend = factory();

    // Восстанавливаем пользовательскую громкость в новой backend-сессии.
    await newBackend.setVolume(_volume);

    _backend = newBackend;
    _bindBackend(newBackend);

    _status = PlaybackStatus.idle;
    _statusController.add(_status);
    _positionController.add(Duration.zero);
    _durationController.add(null);
  }


  void _bindBackend(AudioBackend backend) {
    final generation = ++_backendGeneration;

    _statusSubscription = backend.playbackStatusStream.listen((status) {
      if (generation != _backendGeneration || _disposed) return;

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

    _positionSubscription = backend.positionStream.listen((position) {
      if (generation != _backendGeneration || _disposed) return;
      _positionController.add(position);
    });

    _durationSubscription = backend.durationStream.listen((duration) {
      if (generation != _backendGeneration || _disposed) return;
      if (!_hasKnownDurationOverride) {
        _durationController.add(duration);
      }
    });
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
    if (_disposed) return;
    _disposed = true;

    await _statusSubscription?.cancel();
    await _positionSubscription?.cancel();
    await _durationSubscription?.cancel();

    await _statusController.close();
    await _positionController.close();
    await _durationController.close();

    await _backend.dispose();
  }
}
