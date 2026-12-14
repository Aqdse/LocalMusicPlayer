import 'dart:async';

/// A lease that reserves one application-wide Scanner work slot.
abstract interface class ScanWorkLease {
  /// Releases the slot. Repeated calls are harmless.
  void release();
}

/// Coordinates expensive per-file Scanner work across all Sources.
abstract interface class ScanWorkScheduler {
  Future<ScanWorkLease?> acquire({
    required bool Function() shouldStop,
    required Future<void> stopSignal,
  });
}

/// Serializes file processing globally and defers new work while playback is
/// loading or buffering. A pause/cancel signal interrupts the wait.
final class DefaultScanWorkScheduler implements ScanWorkScheduler {
  const DefaultScanWorkScheduler({
    bool Function()? isPlaybackCritical,
    Stream<void> Function()? playbackResumed,
  }) : _isPlaybackCritical = isPlaybackCritical ?? _neverCritical,
       _playbackResumed = playbackResumed;

  final bool Function() _isPlaybackCritical;
  final Stream<void> Function()? _playbackResumed;
  Future<void> _tail = Future<void>.value();

  static bool _neverCritical() => false;

  @override
  Future<ScanWorkLease?> acquire({
    required bool Function() shouldStop,
    required Future<void> stopSignal,
  }) async {
    final predecessor = _tail;
    final release = Completer<void>();
    _tail = release.future;
    await predecessor;

    var ownershipTransferred = false;
    try {
      while (!shouldStop()) {
        if (!_isPlaybackCritical()) {
          ownershipTransferred = true;
          return _DefaultScanWorkLease(release);
        }

        final resumed = _playbackResumed;
        if (resumed == null) {
          await stopSignal;
          return null;
        }

        final wake = Completer<void>();
        final playbackSubscription = resumed().listen((_) {
          if (!wake.isCompleted) wake.complete();
        });
        final stopSubscription = stopSignal.asStream().listen((_) {
          if (!wake.isCompleted) wake.complete();
        });
        if (!_isPlaybackCritical() || shouldStop()) {
          if (!wake.isCompleted) wake.complete();
        }

        await wake.future;
        await playbackSubscription.cancel();
        await stopSubscription.cancel();
      }
      return null;
    } finally {
      if (!ownershipTransferred) release.complete();
    }
  }
}

final class _DefaultScanWorkLease implements ScanWorkLease {
  _DefaultScanWorkLease(this._release);
  final Completer<void> _release;
  bool _released = false;

  @override
  void release() {
    if (_released) return;
    _released = true;
    _release.complete();
  }
}
