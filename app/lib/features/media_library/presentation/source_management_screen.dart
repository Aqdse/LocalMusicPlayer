import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../domain/source_management.dart';
import '../domain/source_management_models.dart';
import '../scanner/media_library_scanner.dart';
import '../scanner/scan_event.dart';
import '../scanner/scan_progress.dart';
import '../scanner/scan_request.dart';
import '../scanner/scan_result.dart';
import '../scanner/scan_session.dart';
import '../scanner/scan_launch_coordinator.dart';

class SourceManagementScreen extends StatefulWidget {
  const SourceManagementScreen({
    super.key,
    required this.sourceManagement,
    required this.scanner,
    this.scanLaunchCoordinator,
  });

  final SourceManagement? sourceManagement;
  final MediaLibraryScanner? scanner;
  final ScanLaunchCoordinator? scanLaunchCoordinator;

  @override
  State<SourceManagementScreen> createState() => _SourceManagementScreenState();
}

class _SourceManagementScreenState extends State<SourceManagementScreen> {
  List<MediaLibrarySource> _sources = const [];
  final Map<String, ScanSession> _sessions = {};
  final Map<String, StreamSubscription<ScanEvent>> _subscriptions = {};
  final Map<String, String> _pausedScanIds = {};
  final Map<String, ScanProgress> _progress = {};
  final Map<String, ScanMode> _selectedModes = {};
  final Map<String, String> _scanErrors = {};
  final Set<String> _busySources = {};
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    unawaited(_loadSources());
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions.values) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }

  bool _isCurrentSession(String sourceId, ScanSession session) {
    final coordinator = widget.scanLaunchCoordinator;
    return coordinator == null ||
        identical(coordinator.activeSessionForSource(sourceId), session);
  }

  void _discardSession(String sourceId, {ScanSession? expected}) {
    if (expected != null && !identical(_sessions[sourceId], expected)) return;
    _sessions.remove(sourceId);
    final subscription = _subscriptions.remove(sourceId);
    if (subscription != null) unawaited(subscription.cancel());
  }

  Future<void> _loadSources() async {
    final management = widget.sourceManagement;
    if (management == null) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Управление источниками пока недоступно на этой платформе.';
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final sources = await management.getSources();
      final pausedRunsBySource = <String, List<ScanProgress>>{};
      final pausedRunErrors = <String, String>{};
      final scanner = widget.scanner;
      if (scanner != null) {
        await Future.wait(sources.map((source) async {
          try {
            pausedRunsBySource[source.sourceId] =
                await scanner.getPausedRunsForSource(source.sourceId);
          } catch (error) {
            pausedRunErrors[source.sourceId] = error.toString();
          }
        }));
      }
      if (!mounted) return;
      // The coordinator is authoritative about whether a session is still
      // active. Drop stale UI handles before rebuilding the Source cards.
      final coordinator = widget.scanLaunchCoordinator;
      if (coordinator != null) {
        for (final source in sources) {
          final tracked = _sessions[source.sourceId];
          if (tracked != null &&
              !identical(coordinator.activeSessionForSource(source.sourceId), tracked)) {
            _discardSession(source.sourceId, expected: tracked);
          }
        }
      }
      setState(() {
        _sources = sources;
        for (final source in sources) {
          final id = source.sourceId;
          if (_sessions.containsKey(id)) continue;
          final pausedRuns = pausedRunsBySource[id] ?? const <ScanProgress>[];
          if (pausedRuns.isNotEmpty) {
            _pausedScanIds[id] = pausedRuns.first.scanId;
            _progress[id] = pausedRuns.first;
            if (pausedRuns.length > 1) {
              _scanErrors[id] =
                  'Найдено несколько приостановленных запусков; доступен последний.';
            }
          } else {
            _pausedScanIds.remove(id);
          }
          final queryError = pausedRunErrors[id];
          if (queryError != null) {
            _scanErrors[id] =
                'Не удалось восстановить состояние сканирования: $queryError';
          }
        }
        _isLoading = false;
      });
      for (final source in sources) {
        final active = widget.scanLaunchCoordinator?.activeSessionForSource(source.sourceId);
        if (active != null && !_sessions.containsKey(source.sourceId)) {
          _attachSession(source.sourceId, active);
        }
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Не удалось загрузить источники: $error';
      });
    }
  }

  Future<void> _addSource({required bool folder}) async {
    final management = widget.sourceManagement;
    if (management == null) return;
    try {
      final result = folder
          ? await management.addFolderSource()
          : await management.addSingleFileSource();
      if (!mounted) return;
      final message = switch (result.outcome) {
        SourceAddOutcome.added => folder
            ? 'Папка добавлена в Sources'
            : 'Файл добавлен в Sources',
        SourceAddOutcome.cancelled => null,
        SourceAddOutcome.uriConflict => 'Этот ресурс уже добавлен в Sources',
        SourceAddOutcome.accessCouldNotBeVerified =>
          'Не удалось проверить доступ к выбранному ресурсу',
      };
      if (message != null) _showMessage(message);
      if (result.outcome == SourceAddOutcome.added) {
        await _loadSources();
        await _notifyAutomaticLaunch(result.source);
      }
    } catch (error) {
      if (mounted) _showMessage('Не удалось добавить источник: $error');
    }
  }

  Future<void> _setEnabled(MediaLibrarySource source, bool enabled) async {
    final management = widget.sourceManagement;
    if (management == null) return;
    await _runSourceAction(source.sourceId, () async {
      final updated = await management.setEnabled(
        sourceId: source.sourceId,
        enabled: enabled,
      );
      if (!updated) throw StateError('Источник больше не существует.');
      await _loadSources();
      if (enabled) {
        MediaLibrarySource? refreshed;
        for (final item in await management.getSources()) {
          if (item.sourceId == source.sourceId) {
            refreshed = item;
            break;
          }
        }
        await _notifyAutomaticLaunch(refreshed);
      } else {
        await widget.scanLaunchCoordinator?.sourceDisabledOrRemoved(source.sourceId);
      }
    });
  }

  Future<void> _notifyAutomaticLaunch(MediaLibrarySource? source) async {
    final coordinator = widget.scanLaunchCoordinator;
    if (coordinator == null) return;
    await coordinator.sourceAddedOrAvailable(source);
    if (source == null || !mounted || _sessions.containsKey(source.sourceId)) return;
    final session = coordinator.activeSessionForSource(source.sourceId);
    if (session != null) _attachSession(source.sourceId, session);
  }

  Future<void> _restoreAccess(MediaLibrarySource source) async {
    final management = widget.sourceManagement;
    if (management == null) return;
    await _runSourceAction(source.sourceId, () async {
      final updated = await management.restoreAccess(source.sourceId);
      if (updated == null) throw StateError('Источник больше не существует.');
      await _loadSources();
      if (updated.accessStatus == MediaLibrarySourceAccessStatus.available &&
          _scanErrors[source.sourceId] == _issueLabel(ScanIssueCode.sourceUnavailable)) {
        if (mounted) {
          setState(() => _scanErrors.remove(source.sourceId));
        }
      }
      await _notifyAutomaticLaunch(updated);
      _showMessage(
        updated.accessStatus == MediaLibrarySourceAccessStatus.available
            ? 'Доступ к источнику восстановлен'
            : 'Доступ пока недоступен',
      );
    });
  }

  Future<void> _removeSource(MediaLibrarySource source) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить источник?'),
        content: Text(
          'Источник «' + source.displayName + '» будет удалён из Sources. '
          'Музыкальные файлы на диске не удаляются.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Удалить источник'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final management = widget.sourceManagement;
    if (management == null) return;
    await _runSourceAction(source.sourceId, () async {
      final removed = await management.removeSource(source.sourceId);
      if (!removed) throw StateError('Источник больше не существует.');
      _pausedScanIds.remove(source.sourceId);
      await widget.scanLaunchCoordinator?.sourceDisabledOrRemoved(source.sourceId);
      await _loadSources();
    });
  }

  Future<void> _runSourceAction(
    String sourceId,
    Future<void> Function() action,
  ) async {
    if (_busySources.contains(sourceId)) return;
    setState(() => _busySources.add(sourceId));
    try {
      await action();
    } catch (error) {
      if (mounted) _showMessage('Операция не выполнена: $error');
    } finally {
      if (mounted) setState(() => _busySources.remove(sourceId));
    }
  }

  Future<void> _startScan(MediaLibrarySource source) async {
    final scanner = widget.scanner;
    if (scanner == null) {
      _showMessage('Сканирование недоступно на этой платформе.');
      return;
    }
    final existingSession = _sessions[source.sourceId];
    if (existingSession != null) {
      if (_isCurrentSession(source.sourceId, existingSession)) return;
      // A completed session can outlive its UI handle after an interrupted
      // access check. It must not block a fresh scan attempt.
      _discardSession(source.sourceId, expected: existingSession);
    }
    final mode = _selectedModes[source.sourceId] ?? ScanMode.automatic;
    setState(() {
      _scanErrors.remove(source.sourceId);
      _busySources.add(source.sourceId);
    });
    try {
      final request = mode == ScanMode.automatic
          ? ScanRequest.automatic(sourceId: source.sourceId)
          : ScanRequest(sourceId: source.sourceId, mode: mode);
      final session = widget.scanLaunchCoordinator == null
          ? scanner.start(request)
          : await widget.scanLaunchCoordinator!.startManual(request);
      _attachSession(source.sourceId, session);
    } catch (error) {
      if (mounted) {
        setState(() => _scanErrors[source.sourceId] = error.toString());
      }
    } finally {
      if (mounted) setState(() => _busySources.remove(source.sourceId));
    }
  }

  Future<void> _resumeScan(MediaLibrarySource source) async {
    final scanner = widget.scanner;
    final scanId = _pausedScanIds[source.sourceId];
    if (scanner == null || scanId == null) return;
    setState(() {
      _busySources.add(source.sourceId);
      _scanErrors.remove(source.sourceId);
    });
    try {
      final coordinator = widget.scanLaunchCoordinator;
      final session = coordinator == null
          ? await scanner.resume(scanId)
          : await coordinator.resume(source.sourceId, scanId);
      if (!mounted) {
        await session.cancel();
        return;
      }
      _attachSession(source.sourceId, session);
    } catch (error) {
      if (mounted) {
        setState(() => _scanErrors[source.sourceId] = error.toString());
      }
    } finally {
      if (mounted) setState(() => _busySources.remove(source.sourceId));
    }
  }

  void _attachSession(String sourceId, ScanSession session) {
    _sessions[sourceId] = session;
    final previousSubscription = _subscriptions.remove(sourceId);
    if (previousSubscription != null) {
      unawaited(previousSubscription.cancel());
    }
    _subscriptions[sourceId] = session.events.listen(
      (event) {
        if (!mounted) return;
        if (event is ScanProgressChanged) {
          setState(() => _progress[sourceId] = event.progress);
        } else if (event is ScanIssueOccurred) {
          setState(() => _scanErrors[sourceId] = _issueLabel(event.code));
        }
      },
      onError: (Object error) {
        if (mounted) setState(() => _scanErrors[sourceId] = error.toString());
      },
    );
    setState(() => _sessions[sourceId] = session);
    unawaited(
      session.result.then(
        (result) {
          if (!mounted || !identical(_sessions[sourceId], session)) return;
          setState(() {
            _progress[sourceId] = result.progress;
            _sessions.remove(sourceId);
            _subscriptions.remove(sourceId);
            if (result.outcome == ScanOutcome.paused) {
              _pausedScanIds[sourceId] = session.scanId;
            } else {
              _pausedScanIds.remove(sourceId);
            }
          });
          _showMessage(_outcomeLabel(result));
        },
        onError: (Object error) {
          if (!mounted || !identical(_sessions[sourceId], session)) return;
          setState(() {
            _sessions.remove(sourceId);
            _subscriptions.remove(sourceId);
            _scanErrors[sourceId] = error.toString();
          });
        },
      ),
    );
  }

  Future<void> _pauseScan(MediaLibrarySource source) async {
    final session = _sessions[source.sourceId];
    if (session == null) return;
    try {
      final accepted = await session.pause();
      if (!accepted && mounted) _showMessage('Пауза уже не может быть применена.');
    } catch (error) {
      if (mounted) _showMessage('Не удалось приостановить сканирование: $error');
    }
  }

  Future<void> _cancelScan(MediaLibrarySource source) async {
    final session = _sessions[source.sourceId];
    if (session == null) return;
    try {
      final accepted = await session.cancel();
      if (!accepted && mounted) _showMessage('Отмена уже не может быть применена.');
    } catch (error) {
      if (mounted) _showMessage('Не удалось отменить сканирование: $error');
    }
  }

  String _issueLabel(ScanIssueCode code) => switch (code) {
        ScanIssueCode.sourceUnavailable => 'Источник недоступен',
        ScanIssueCode.accessDenied => 'Нет доступа к источнику',
        ScanIssueCode.enumerationPartial => 'Часть файлов не удалось перечислить',
        ScanIssueCode.enumerationFailed => 'Не удалось прочитать источник',
        ScanIssueCode.fileMetadataUnavailable => 'Не удалось прочитать метаданные файла',
        ScanIssueCode.fileProcessingFailed => 'Не удалось обработать аудиофайл',
        ScanIssueCode.trackIdentityFailed => 'Не удалось определить Track',
        ScanIssueCode.registrationRejected => 'Регистрация файла отклонена',
        ScanIssueCode.registrationConflict => 'Конфликт при регистрации файла',
        ScanIssueCode.persistenceFailed => 'Ошибка сохранения в библиотеку',
        ScanIssueCode.unexpected => 'Непредвиденная ошибка сканирования',
      };

  String _outcomeLabel(ScanResult result) => switch (result.outcome) {
        ScanOutcome.completed => 'Сканирование завершено',
        ScanOutcome.paused => 'Сканирование приостановлено',
        ScanOutcome.cancelled => 'Сканирование отменено',
        ScanOutcome.failed => 'Сканирование завершилось с ошибкой',
      };

  String _statusLabel(ScanStatus status) => switch (status) {
        ScanStatus.queued => 'В очереди',
        ScanStatus.running => 'Сканирование',
        ScanStatus.paused => 'Приостановлено',
        ScanStatus.completed => 'Завершено',
        ScanStatus.failed => 'Ошибка',
        ScanStatus.cancelled => 'Отменено',
      };

  String _accessLabel(MediaLibrarySourceAccessStatus status) => switch (status) {
        MediaLibrarySourceAccessStatus.available => 'Доступен',
        MediaLibrarySourceAccessStatus.unavailable => 'Недоступен',
        MediaLibrarySourceAccessStatus.permissionDenied => 'Нет разрешения',
      };

  String _modeLabel(ScanMode mode) => switch (mode) {
        ScanMode.automatic => 'Автоматически',
        ScanMode.light => 'Light',
        ScanMode.incremental => 'Incremental',
        ScanMode.full => 'Full',
      };

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final available = widget.sourceManagement != null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sources'),
        actions: [
          IconButton(
            tooltip: 'Обновить список',
            onPressed: _isLoading ? null : _loadSources,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: !available
          ? Center(child: Text(_loadError ?? 'Sources недоступны.'))
          : _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _loadError != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_loadError!),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _loadSources,
                            child: const Text('Повторить'),
                          ),
                        ],
                      ),
                    )
                  : _buildSourceList(),
      floatingActionButton: available
          ? PopupMenuButton<String>(
              tooltip: 'Добавить источник',
              icon: const Icon(Icons.add),
              onSelected: (value) => _addSource(folder: value == 'folder'),
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'folder',
                  child: ListTile(
                    leading: Icon(Icons.folder_outlined),
                    title: Text('Добавить папку'),
                  ),
                ),
                PopupMenuItem(
                  value: 'file',
                  child: ListTile(
                    leading: Icon(Icons.audio_file_outlined),
                    title: Text('Добавить отдельный файл'),
                  ),
                ),
              ],
            )
          : null,
    );
  }

  Widget _buildSourceList() {
    if (_sources.isEmpty) {
      return Center(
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
              const SizedBox(height: 16),
              Text(
                'Пока нет музыкальных источников',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Добавьте папку с музыкой или отдельный аудиофайл.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
      itemCount: _sources.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) => _buildSourceCard(_sources[index]),
    );
  }

  Widget _buildSourceCard(MediaLibrarySource source) {
    final id = source.sourceId;
    final session = _sessions[id];
    final progress = _progress[id];
    final busy = _busySources.contains(id);
    final accessAvailable =
        source.accessStatus == MediaLibrarySourceAccessStatus.available;
    final canScan = source.isEnabled && accessAvailable && widget.scanner != null;
    final pausedId = _pausedScanIds[id];
    final active = session != null && _isCurrentSession(id, session);
    final mode = _selectedModes[id] ?? ScanMode.automatic;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  source.sourceType == MediaLibrarySourceType.folder
                      ? Icons.folder_outlined
                      : Icons.audio_file_outlined,
                  size: 30,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(source.displayName,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        (source.sourceType == MediaLibrarySourceType.folder
                                ? 'Папка'
                                : 'Отдельный файл') +
                            ' · ' +
                            _accessLabel(source.accessStatus),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: source.isEnabled,
                  onChanged: busy || active
                      ? null
                      : (value) => _setEnabled(source, value),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              source.sourceUri,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            if (!accessAvailable) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: busy || active ? null : () => _restoreAccess(source),
                  icon: const Icon(Icons.folder_open),
                  label: const Text('Восстановить доступ'),
                ),
              ),
            ],
            if (progress != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(_statusLabel(progress.status)),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      'Найдено: ' + progress.filesDiscovered.toString() +
                          ' · Новых: ' + progress.filesNew.toString() +
                          ' · Изменено: ' + progress.filesChanged.toString() +
                          ' · Ошибок: ' + progress.errorCount.toString(),
                      textAlign: TextAlign.end,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
            if (_scanErrors[id] != null) ...[
              const SizedBox(height: 8),
              Text(
                _scanErrors[id]!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DropdownButton<ScanMode>(
                  value: mode,
                  onChanged: active || !canScan
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _selectedModes[id] = value);
                          }
                        },
                  items: ScanMode.values
                      .map((value) => DropdownMenuItem(
                            value: value,
                            child: Text(_modeLabel(value)),
                          ))
                      .toList(growable: false),
                ),
                if (active) ...[
                  FilledButton.tonalIcon(
                    onPressed: () => _pauseScan(source),
                    icon: const Icon(Icons.pause),
                    label: const Text('Пауза'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _cancelScan(source),
                    icon: const Icon(Icons.stop),
                    label: const Text('Отмена'),
                  ),
                ] else if (pausedId != null) ...[
                  FilledButton.icon(
                    onPressed: canScan && !busy ? () => _resumeScan(source) : null,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Продолжить'),
                  ),
                ] else
                  FilledButton.icon(
                    onPressed: canScan && !busy ? () => _startScan(source) : null,
                    icon: const Icon(Icons.manage_search),
                    label: const Text('Сканировать'),
                  ),
                TextButton.icon(
                  onPressed: busy || active ? null : () => _removeSource(source),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Удалить'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
