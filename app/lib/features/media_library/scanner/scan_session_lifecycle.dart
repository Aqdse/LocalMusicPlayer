import 'scan_progress.dart';

/// Requested cooperative stop for the current Scanner session.
enum ScanStopRequest { pause, cancel }

/// Internal lifecycle coordinator for one Scanner session.
///
/// This class owns only in-memory state transitions. It does not persist
/// ScanRun state, emit public events, or perform enumeration/registration.
/// The orchestration layer must persist a requested pause/cancellation before
/// completing the corresponding session result.
final class ScanSessionLifecycle {
  ScanStatus _status = ScanStatus.queued;
  ScanStopRequest? _requestedStop;
  bool _fileOperationInFlight = false;

  ScanStatus get status => _status;
  ScanStopRequest? get requestedStop => _requestedStop;
  bool get hasFileOperationInFlight => _fileOperationInFlight;

  bool get isStopped =>
      _status == ScanStatus.paused ||
      _status == ScanStatus.completed ||
      _status == ScanStatus.failed ||
      _status == ScanStatus.cancelled;

  /// Moves a newly-created session from queued to running exactly once.
  bool start() {
    if (_status != ScanStatus.queued) return false;
    _status = ScanStatus.running;
    return true;
  }

  /// Reserves the single per-session file-operation slot.
  ///
  /// A pending pause or cancellation prevents another file from starting.
  bool beginFileOperation() {
    if (_status != ScanStatus.running ||
        _requestedStop != null ||
        _fileOperationInFlight) {
      return false;
    }
    _fileOperationInFlight = true;
    return true;
  }

  /// Releases the active file-operation slot at its safe boundary.
  ///
  /// The orchestration layer must persist a requested stop before calling
  /// [completeRequestedStop].
  bool endFileOperation() {
    if (!_fileOperationInFlight) return false;
    _fileOperationInFlight = false;
    return true;
  }

  /// Requests a cooperative pause while running.
  ///
  /// The current file operation, if any, may finish, but no next file may
  /// begin. A previously requested cancellation cannot be downgraded.
  bool requestPause() {
    if (_status != ScanStatus.running || _requestedStop != null) {
      return false;
    }
    _requestedStop = ScanStopRequest.pause;
    return true;
  }

  /// Requests cancellation. Cancellation supersedes a pending pause.
  ///
  /// A queued session can be cancelled before it starts.
  bool requestCancel() {
    if (_status == ScanStatus.queued) {
      _status = ScanStatus.cancelled;
      _requestedStop = ScanStopRequest.cancel;
      return true;
    }
    if (_status != ScanStatus.running ||
        _requestedStop == ScanStopRequest.cancel) {
      return false;
    }
    _requestedStop = ScanStopRequest.cancel;
    return true;
  }

  /// Applies a pending pause/cancellation after the active file boundary.
  ///
  /// The caller must persist the matching ScanRun status before invoking
  /// this method. No transition is made while a file operation is in flight.
  bool completeRequestedStop() {
    if (_status != ScanStatus.running || _fileOperationInFlight) {
      return false;
    }
    switch (_requestedStop) {
      case ScanStopRequest.pause:
        _status = ScanStatus.paused;
        return true;
      case ScanStopRequest.cancel:
        _status = ScanStatus.cancelled;
        return true;
      case null:
        return false;
    }
  }

  /// Completes successfully only when no stop or file operation is pending.
  bool completeSuccessfully() {
    if (_status != ScanStatus.running ||
        _requestedStop != null ||
        _fileOperationInFlight) {
      return false;
    }
    _status = ScanStatus.completed;
    return true;
  }

  /// Marks failure after active work has reached a safe boundary.
  bool fail() {
    if ((_status != ScanStatus.queued && _status != ScanStatus.running) ||
        _fileOperationInFlight ||
        _requestedStop != null) {
      return false;
    }
    _status = ScanStatus.failed;
    return true;
  }
}
