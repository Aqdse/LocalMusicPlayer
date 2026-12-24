import 'dart:async';

import '../../../core/database/contracts/scan_repository.dart';
import '../domain/source_management.dart';
import '../domain/source_management_models.dart';
import 'scan_launch_coordinator.dart';
import 'scan_strategy_policy.dart';

/// App-lifetime safety net; not an OS background service.
/// The strategy policy owns the Full interval; ticks only check for due work.
final class PeriodicFullReconciliationScheduler {
  PeriodicFullReconciliationScheduler({
    required SourceManagement sources,
    required ScanRepository repository,
    required ScanLaunchCoordinator coordinator,
    required int Function() nowUtcMilliseconds,
    required bool Function() isPlaybackCritical,
    ScanStrategyPolicy policy = const ScanStrategyPolicy(),
    this.checkInterval = const Duration(hours: 1),
    void Function(String message, Object error)? onError,
  }) : _sources = sources,
       _repository = repository,
       _coordinator = coordinator,
       _now = nowUtcMilliseconds,
       _isPlaybackCritical = isPlaybackCritical,
       _policy = policy,
       _onError = onError {
    if (checkInterval <= Duration.zero) {
      throw ArgumentError.value(checkInterval, 'checkInterval');
    }
  }

  final SourceManagement _sources;
  final ScanRepository _repository;
  final ScanLaunchCoordinator _coordinator;
  final int Function() _now;
  final bool Function() _isPlaybackCritical;
  final ScanStrategyPolicy _policy;
  final Duration checkInterval;
  final void Function(String message, Object error)? _onError;
  Timer? _timer;
  Future<void>? _pending;
  bool _disposed = false;

  /// Call after startup recovery and initial automatic launches.
  void start() {
    if (_disposed || _timer != null) return;
    _timer = Timer.periodic(checkInterval, (_) => unawaited(tick()));
    unawaited(tick());
  }

  bool _safe() => !_disposed && !_isPlaybackCritical();

  /// Coalesces overlapping ticks. A deferred Source is checked again next tick.
  Future<void> tick() {
    if (!_safe()) return Future<void>.value();
    return _pending ??= _check().whenComplete(() => _pending = null);
  }

  Future<void> _check() async {
    try {
      final sources = await _sources.getSources();
      for (final source in sources) {
        if (!_safe()) return;
        if (!source.isEnabled ||
            source.accessStatus != MediaLibrarySourceAccessStatus.available) {
          continue;
        }
        try {
          await _coordinator.startPeriodicFullIfDue(
            source.sourceId,
            isSafe: _safe,
            isDue: () async {
              final state = await _repository.getStateForSource(source.sourceId);
              final runs = await _repository.getRunsForSource(source.sourceId);
              final decision = _policy.decide(
                sourceState: state,
                nowUtcMilliseconds: _now(),
                recentRuns: runs,
              );
              return decision.reason == ScanStrategyReason.fullReconciliationDue;
            },
          );
        } catch (error) {
          _report('Periodic Full check failed for ${source.sourceId}', error);
        }
      }
    } catch (error) {
      _report('Periodic Full source enumeration failed', error);
    }
  }

  void _report(String message, Object error) {
    try {
      _onError?.call(message, error);
    } catch (_) {
      // Diagnostics must not interrupt scheduling.
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    await _pending;
  }
}
