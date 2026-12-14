import 'dart:async';
import 'dart:collection';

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
    Future<void> Function(String message)? onDiagnostic,
  });
}

/// Serializes file processing globally and defers new work while playback is
/// loading or buffering. A pause/cancel signal interrupts both queue waiting
/// and playback-critical waiting.
final class DefaultScanWorkScheduler implements ScanWorkScheduler {
  DefaultScanWorkScheduler({
    bool Function()? isPlaybackCritical,
    Stream<void> Function()? playbackResumed,
  }) : _isPlaybackCritical = isPlaybackCritical ?? _neverCritical,
       _playbackResumed = playbackResumed;

  final bool Function() _isPlaybackCritical;
  final Stream<void> Function()? _playbackResumed;
  final Queue<_ScanWorkWaiter> _waiters = Queue<_ScanWorkWaiter>();
  bool _slotHeld = false;

  static bool _neverCritical() => false;

  @override
  Future<ScanWorkLease?> acquire({
    required bool Function() shouldStop,
    required Future<void> stopSignal,
    Future<void> Function(String message)? onDiagnostic,
  }) async {
    if (shouldStop()) return null;
    if (_slotHeld || _waiters.isNotEmpty) {
      await _report(onDiagnostic, 'RESOURCE wait=GLOBAL_WORK_SLOT_BUSY');
    }

    final waiter = _ScanWorkWaiter();
    _waiters.addLast(waiter);
    _grantNext();

    final grantedLease = await Future.any<ScanWorkLease?>([
      waiter.granted.future,
      stopSignal.then<ScanWorkLease?>((_) => null),
    ]);

    if (grantedLease == null) {
      _waiters.remove(waiter);
      waiter.lease?.release();
      _grantNext();
      await _report(onDiagnostic, 'RESOURCE acquisition=aborted reason=STOP_REQUESTED');
      return null;
    }

    if (shouldStop()) {
      grantedLease.release();
      await _report(onDiagnostic, 'RESOURCE acquisition=aborted reason=STOP_REQUESTED');
      return null;
    }

    try {
      var playbackWaitReported = false;
      while (_isPlaybackCritical()) {
        if (!playbackWaitReported) {
          playbackWaitReported = true;
          await _report(onDiagnostic, 'RESOURCE wait=PLAYBACK_LOADING_OR_BUFFERING');
        }
        if (shouldStop()) {
          grantedLease.release();
          await _report(onDiagnostic, 'RESOURCE acquisition=aborted reason=STOP_REQUESTED');
          return null;
        }

        final resumed = _playbackResumed;
        if (resumed == null) {
          await stopSignal;
          grantedLease.release();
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
      if (shouldStop()) {
        grantedLease.release();
        await _report(onDiagnostic, 'RESOURCE acquisition=aborted reason=STOP_REQUESTED');
        return null;
      }
      await _report(onDiagnostic, 'RESOURCE acquired maxConcurrentFileProcessing=1');
      return grantedLease;
    } catch (_) {
      grantedLease.release();
      rethrow;
    }
  }

  Future<void> _report(
    Future<void> Function(String message)? onDiagnostic,
    String message,
  ) async {
    try {
      await onDiagnostic?.call(message);
    } catch (_) {
      // Resource diagnostics are observational and cannot block scanning.
    }
  }

  void _grantNext() {
    if (_slotHeld) return;
    while (_waiters.isNotEmpty) {
      final waiter = _waiters.removeFirst();
      if (waiter.granted.isCompleted) continue;

      _slotHeld = true;
      final lease = _DefaultScanWorkLease(_release);
      waiter.lease = lease;
      waiter.granted.complete(lease);
      return;
    }
  }

  void _release() {
    if (!_slotHeld) return;
    _slotHeld = false;
    _grantNext();
  }
}

final class _ScanWorkWaiter {
  final Completer<ScanWorkLease> granted = Completer<ScanWorkLease>();
  ScanWorkLease? lease;
}

final class _DefaultScanWorkLease implements ScanWorkLease {
  _DefaultScanWorkLease(this._onRelease);

  final void Function() _onRelease;
  bool _released = false;

  @override
  void release() {
    if (_released) return;
    _released = true;
    _onRelease();
  }
}
