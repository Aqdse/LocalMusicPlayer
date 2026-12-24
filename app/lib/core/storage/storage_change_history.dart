import 'dart:async';

import 'storage_change_event.dart';
import 'storage_resource_ref.dart';

/// In-memory continuity ledger for filesystem observations.
///
/// History starts invalid after every process start. A completed Full scan can
/// establish a baseline only while its watcher remains alive and emits no
/// changes during that scan. Any event, error, completion, or resource change
/// invalidates continuity until another successful Full scan.
final class StorageChangeHistory {
  StorageChangeHistory(this._monitor);

  final StorageChangeMonitor? _monitor;
  final Map<String, _SourceWatch> _sources = <String, _SourceWatch>{};

  bool isInvalidated(String sourceId) =>
      _sources[sourceId]?.invalidated ?? true;

  /// Marks a Source unavailable and forces a fresh watcher on recovery.
  void invalidate(String sourceId) => _sources[sourceId]?.loseContinuity();

  Future<void> ensureWatching({
    required String sourceId,
    required StorageResourceRef resource,
  }) async {
    final existing = _sources[sourceId];
    if (existing != null) {
      if (existing.locator != resource.normalizedLocator || !existing.alive) {
        existing.invalidate();
        await existing.subscription?.cancel();
        _sources.remove(sourceId);
      } else {
        return;
      }
    }

    final monitor = _monitor;
    if (monitor == null) {
      _sources[sourceId] = _SourceWatch(resource.normalizedLocator);
      return;
    }

    final state = _SourceWatch(resource.normalizedLocator);
    _sources[sourceId] = state;
    try {
      state.subscription = monitor.watch(resource.locator).listen(
        (_) => state.invalidate(),
        onError: (Object _, StackTrace __) => state.loseContinuity(),
        onDone: state.loseContinuity,
        cancelOnError: false,
      );
    } catch (_) {
      state.loseContinuity();
    }
  }

  /// Captures a generation before Full enumeration.
  int beginFullBaseline(String sourceId) =>
      _sources[sourceId]?.generation ?? -1;

  /// Revalidates only if the same watcher remained healthy and quiet.
  void completeFullBaseline(String sourceId, int generation) {
    final state = _sources[sourceId];
    if (generation >= 0 &&
        state != null &&
        state.generation == generation &&
        state.subscription != null &&
        state.alive) {
      state.invalidated = false;
    }
  }

  Future<void> dispose() async {
    for (final state in _sources.values) {
      await state.subscription?.cancel();
    }
    _sources.clear();
  }
}

final class _SourceWatch {
  _SourceWatch(this.locator);

  final String locator;
  StreamSubscription<StorageChangeEvent>? subscription;
  int generation = 0;
  bool invalidated = true;
  bool alive = true;

  void loseContinuity() {
    invalidate();
    alive = false;
  }

  void invalidate() {
    generation++;
    invalidated = true;
  }
}
