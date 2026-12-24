import 'dart:async';

import '../domain/source_management.dart';
import '../domain/source_management_models.dart';
import 'media_library_scanner.dart';
import 'scan_request.dart';
import 'scan_session.dart';

/// App-level policy for deciding when a Source should be scanned.
/// Scan strategy selection remains the responsibility of ScanStrategyPolicy.
final class ScanLaunchCoordinator {
  ScanLaunchCoordinator({
    required MediaLibraryScanner scanner,
    required SourceManagement sourceManagement,
    void Function(String message, Object error)? onError,
  }) : _scanner = scanner, _sourceManagement = sourceManagement, _onError = onError;

  final MediaLibraryScanner _scanner;
  final SourceManagement _sourceManagement;
  final void Function(String message, Object error)? _onError;
  final Map<String, ScanSession> _sessionsBySource = {};
  final Set<String> _automaticSources = {};
  final Map<String, Future<void>> _operations = {};
  bool _disposed = false;

  ScanSession? activeSessionForSource(String sourceId) => _sessionsBySource[sourceId];

  /// Must run only after interrupted ScanRuns have been recovered.
  Future<void> startEligibleSources() async {
    if (_disposed) return;
    try {
      for (final source in await _sourceManagement.getSources()) {
        try {
          await sourceAddedOrAvailable(source);
        } catch (error) {
          _report('Automatic launch failed for Source ${source.sourceId}', error);
        }
      }
    } catch (error) {
      _report('Could not inspect Sources during startup', error);
    }
  }

  /// Triggered after a Source is added, enabled, or access is restored.
  Future<void> sourceAddedOrAvailable(MediaLibrarySource? source) async {
    if (_disposed || source == null || !source.isEnabled ||
        source.accessStatus != MediaLibrarySourceAccessStatus.available) return;
    try {
      await _serialize(source.sourceId, () async {
      if (_disposed || _sessionsBySource.containsKey(source.sourceId)) return;
      // A paused run is durable user state; do not silently replace it.
      final paused = await _scanner.getPausedRunsForSource(source.sourceId);
      if (_disposed || paused.isNotEmpty ||
          _sessionsBySource.containsKey(source.sourceId)) return;
      try {
        final session = _scanner.start(
          ScanRequest.automatic(sourceId: source.sourceId),
        );
        _track(source.sourceId, session, automatic: true);
      } catch (error) {
        _report('Automatic scan could not start for ${source.sourceId}', error);
      }
      });
    } catch (error) {
      _report('Automatic launch failed for Source ${source.sourceId}', error);
    }
  }

  /// Periodic work never takes over a user or automatic session.
  Future<bool> startPeriodicFullIfDue(
    String sourceId, {
    required Future<bool> Function() isDue,
    required bool Function() isSafe,
  }) {
    return _serialize(sourceId, () async {
      if (_disposed || !isSafe() || _sessionsBySource.containsKey(sourceId)) {
        return false;
      }
      final sources = await _sourceManagement.getSources();
      final eligible = sources.any((source) =>
          source.sourceId == sourceId && source.isEnabled &&
          source.accessStatus == MediaLibrarySourceAccessStatus.available);
      if (!eligible || _disposed || !isSafe()) return false;
      final paused = await _scanner.getPausedRunsForSource(sourceId);
      if (paused.isNotEmpty || _disposed || !isSafe()) return false;
      if (!await isDue() || _disposed || !isSafe()) return false;
      final session = _scanner.start(
        ScanRequest(sourceId: sourceId, mode: ScanMode.full),
      );
      _track(sourceId, session, automatic: true);
      return true;
    });
  }

  Future<void> sourceDisabledOrRemoved(String sourceId) async {
    if (_disposed) return;
    await _serialize(sourceId, () async {
      final session = _sessionsBySource[sourceId];
      if (session == null) return;
      try {
        await session.cancel();
        await session.result;
      } catch (error) {
        _report('Could not stop automatic scan for $sourceId', error);
      } finally {
        _automaticSources.remove(sourceId);
        if (identical(_sessionsBySource[sourceId], session)) {
          _sessionsBySource.remove(sourceId);
        }
      }
    });
  }

  /// User-requested work has priority over an automatic session for the Source.
  Future<ScanSession> startManual(ScanRequest request) {
    return _serialize(request.sourceId, () async {
      if (_disposed) throw StateError('ScanLaunchCoordinator is disposed.');
      final active = _sessionsBySource[request.sourceId];
      if (active != null) {
        if (!_automaticSources.contains(request.sourceId)) {
          throw StateError('A scan is already active for this Source.');
        }
        try {
          await active.cancel();
          await active.result;
        } finally {
          _automaticSources.remove(request.sourceId);
          if (identical(_sessionsBySource[request.sourceId], active)) {
            _sessionsBySource.remove(request.sourceId);
          }
        }
      }
      if (_disposed) throw StateError('ScanLaunchCoordinator is disposed.');
      final session = _scanner.start(request);
      _track(request.sourceId, session, automatic: false);
      return session;
    });
  }

  /// Resumes a paused run under the same per-Source serialization as all
  /// automatic and manual launches.
  Future<ScanSession> resume(String sourceId, String scanId) {
    return _serialize(sourceId, () async {
      if (_disposed) throw StateError('ScanLaunchCoordinator is disposed.');
      if (_sessionsBySource.containsKey(sourceId)) {
        throw StateError('A scan is already active for this Source.');
      }
      final session = await _scanner.resume(scanId);
      if (_disposed) {
        await session.cancel();
        throw StateError('ScanLaunchCoordinator is disposed.');
      }
      _track(sourceId, session, automatic: false);
      return session;
    });
  }

  void _track(String sourceId, ScanSession session, {required bool automatic}) {
    _sessionsBySource[sourceId] = session;
    if (automatic) _automaticSources.add(sourceId);
    unawaited(session.result.then<void>(
      (_) => _release(sourceId, session),
      onError: (Object error, StackTrace _) {
        _report('Scan session failed for $sourceId', error);
        _release(sourceId, session);
      },
    ));
  }

  void _release(String sourceId, ScanSession session) {
    if (identical(_sessionsBySource[sourceId], session)) {
      _sessionsBySource.remove(sourceId);
      _automaticSources.remove(sourceId);
    }
  }

  Future<T> _serialize<T>(String sourceId, Future<T> Function() operation) async {
    final previous = _operations[sourceId];
    final completer = Completer<void>();
    final tail = completer.future;
    _operations[sourceId] = tail;
    if (previous != null) await previous;
    try {
      return await operation();
    } finally {
      completer.complete();
      if (identical(_operations[sourceId], tail)) _operations.remove(sourceId);
    }
  }

  void _report(String message, Object error) {
    try {
      _onError?.call(message, error);
    } catch (_) {
      // Diagnostics are observational and cannot alter launch behavior.
    }
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    Future<void> stopSessions(Iterable<ScanSession> sessions) async {
      await Future.wait(sessions.toSet().map((session) async {
        try {
          await session.cancel();
          await session.result;
        } catch (_) {
          // Shutdown must continue after a failed/stopped session.
        }
      }));
    }

    // Stop sessions first so manual takeovers waiting on an automatic run can
    // finish. Then wait for all per-Source operations before clearing state.
    await stopSessions(_sessionsBySource.values);
    final pendingOperations = _operations.values.toList(growable: false);
    if (pendingOperations.isNotEmpty) {
      await Future.wait(pendingOperations);
    }
    await stopSessions(_sessionsBySource.values);
    _sessionsBySource.clear();
    _automaticSources.clear();
  }
}
