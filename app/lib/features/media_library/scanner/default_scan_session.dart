import 'dart:async';

import 'scan_event.dart';
import 'scan_progress.dart';
import 'scan_request.dart';
import 'scan_result.dart';
import 'scan_session.dart';
import 'scan_session_lifecycle.dart';

/// Concrete session state and event channel used by Scanner orchestration.
///
/// This class deliberately does not persist ScanRun state or perform Storage
/// work. The orchestration layer must persist a requested stop before calling
/// the matching completion method.
final class DefaultScanSession implements ScanSession {
  DefaultScanSession({
    required ScanProgress initialProgress,
    void Function()? onStopRequested,
  }) : _progress = initialProgress,
       _lifecycle = ScanSessionLifecycle(),
       _onStopRequested = onStopRequested {
    if (initialProgress.status != ScanStatus.queued) {
      throw ArgumentError.value(
        initialProgress.status,
        'initialProgress.status',
        'A new session must start in queued state.',
      );
    }
  }

  final ScanSessionLifecycle _lifecycle;
  final void Function()? _onStopRequested;
  final StreamController<ScanEvent> _eventController =
      StreamController<ScanEvent>.broadcast();
  final Completer<ScanResult> _resultCompleter = Completer<ScanResult>();
  final Set<ScanIssueCode> _issues = <ScanIssueCode>{};

  ScanProgress _progress;
  bool _finished = false;
  bool _acceptStopRequests = true;

  @override
  String get scanId => _progress.scanId;

  @override
  Future<ScanResult> get result => _resultCompleter.future;

  ScanStatus get status => _lifecycle.status;

  ScanStopRequest? get requestedStop => _lifecycle.requestedStop;

  ScanProgress get progress => _progress;

  bool get hasFileOperationInFlight => _lifecycle.hasFileOperationInFlight;

  /// Prevents late pause/cancel requests once terminal persistence begins.
  void closeStopRequests() => _acceptStopRequests = false;

  /// Replays the latest progress snapshot to each new listener, then forwards
  /// live events. Only one snapshot is retained, keeping memory bounded for
  /// long scans with many progress updates.
  @override
  Stream<ScanEvent> get events => Stream<ScanEvent>.multi((controller) {
    controller.add(ScanProgressChanged(_progress));
    final subscription = _eventController.stream.listen(
      controller.add,
      onDone: controller.close,
    );
    controller.onCancel = subscription.cancel;
  }, isBroadcast: true);

  /// Starts a queued session and emits its running snapshot.
  bool start() {
    if (_finished || !_lifecycle.start()) return false;
    _publishProgress(_withStatus(ScanStatus.running));
    return true;
  }

  /// Replaces the provisional request mode before a new ScanRun starts.
  ///
  /// Automatic requests begin with [ScanMode.automatic]; orchestration must
  /// resolve that request to a persisted strategy while the session is queued.
  void updateMode(ScanMode mode) {
    _ensureActive();
    if (_lifecycle.status != ScanStatus.queued) {
      throw StateError('The scan mode can only change while queued.');
    }
    _publishProgress(ScanProgress(
      scanId: _progress.scanId,
      sourceId: _progress.sourceId,
      mode: mode,
      status: _progress.status,
      filesDiscovered: _progress.filesDiscovered,
      filesNew: _progress.filesNew,
      filesChanged: _progress.filesChanged,
      errorCount: _progress.errorCount,
    ));
  }

  /// Reserves the single in-flight file operation for this session.
  bool beginFileOperation() => !_finished && _lifecycle.beginFileOperation();

  /// Releases the active file operation at its safe boundary.
  bool endFileOperation() => !_finished && _lifecycle.endFileOperation();

  /// Updates monotonic counters and emits a fresh progress snapshot.
  void updateCounters({
    int? filesDiscovered,
    int? filesNew,
    int? filesChanged,
    int? errorCount,
  }) {
    _ensureActive();
    if (_lifecycle.status != ScanStatus.running) {
      throw StateError('Progress counters can only change while running.');
    }
    final next = ScanProgress(
      scanId: _progress.scanId,
      sourceId: _progress.sourceId,
      mode: _progress.mode,
      status: _lifecycle.status,
      filesDiscovered: filesDiscovered ?? _progress.filesDiscovered,
      filesNew: filesNew ?? _progress.filesNew,
      filesChanged: filesChanged ?? _progress.filesChanged,
      errorCount: errorCount ?? _progress.errorCount,
    );
    if (next.filesDiscovered < _progress.filesDiscovered ||
        next.filesNew < _progress.filesNew ||
        next.filesChanged < _progress.filesChanged ||
        next.errorCount < _progress.errorCount) {
      throw ArgumentError('Scanner progress counters must never decrease.');
    }
    _publishProgress(next);
  }

  /// Publishes a platform-neutral issue code for the current operation.
  ///
  /// The result retains unique issue codes, while the live stream still emits
  /// every occurrence for consumers that need occurrence-level diagnostics.
  void addIssue(ScanIssueCode code) {
    _ensureActive();
    _issues.add(code);
    _eventController.add(ScanIssueOccurred(code));
  }

  /// Accepts a cooperative pause request while the session is running.
  @override
  Future<bool> pause() async {
    if (_finished || !_acceptStopRequests) return false;
    final accepted = _lifecycle.requestPause();
    if (accepted) _onStopRequested?.call();
    return accepted;
  }

  /// Accepts a cooperative cancellation request.
  ///
  /// A queued session is marked cancelled in memory, but its result is not
  /// completed until the caller has persisted that state.
  @override
  Future<bool> cancel() async {
    if (_finished || !_acceptStopRequests) return false;
    final accepted = _lifecycle.requestCancel();
    if (accepted) _onStopRequested?.call();
    return accepted;
  }

  /// Completes a running pause/cancellation after persistence has succeeded.
  ///
  /// The caller must first persist the matching ScanRun status and wait until
  /// any active file operation has ended.
  bool completeRequestedStopAfterPersistence() {
    if (_finished || !_lifecycle.completeRequestedStop()) return false;
    final status = _lifecycle.status;
    final outcome = status == ScanStatus.paused
        ? ScanOutcome.paused
        : ScanOutcome.cancelled;
    _finish(outcome, _withStatus(status));
    return true;
  }

  /// Completes cancellation of a queued session after it has been persisted.
  bool completeQueuedCancellationAfterPersistence() {
    if (_finished ||
        _lifecycle.status != ScanStatus.cancelled ||
        _progress.status != ScanStatus.queued ||
        _lifecycle.requestedStop != ScanStopRequest.cancel) {
      return false;
    }
    _finish(ScanOutcome.cancelled, _withStatus(ScanStatus.cancelled));
    return true;
  }

  /// Completes successfully when no operation or stop request is pending.
  bool completeSuccessfully() {
    if (_finished || !_lifecycle.completeSuccessfully()) return false;
    _finish(ScanOutcome.completed, _withStatus(ScanStatus.completed));
    return true;
  }

  /// Completes as failed after all active work has reached a safe boundary.
  bool fail() {
    if (_finished || !_lifecycle.fail()) return false;
    _finish(ScanOutcome.failed, _withStatus(ScanStatus.failed));
    return true;
  }

  ScanProgress _withStatus(ScanStatus status) => ScanProgress(
    scanId: _progress.scanId,
    sourceId: _progress.sourceId,
    mode: _progress.mode,
    status: status,
    filesDiscovered: _progress.filesDiscovered,
    filesNew: _progress.filesNew,
    filesChanged: _progress.filesChanged,
    errorCount: _progress.errorCount,
  );

  void _publishProgress(ScanProgress progress) {
    _progress = progress;
    _eventController.add(ScanProgressChanged(progress));
  }

  void _finish(ScanOutcome outcome, ScanProgress finalProgress) {
    if (_finished) return;
    _finished = true;
    _publishProgress(finalProgress);
    _resultCompleter.complete(
      ScanResult(
        outcome: outcome,
        progress: finalProgress,
        issues: _issues.toList(growable: false),
      ),
    );
    unawaited(_eventController.close());
  }

  void _ensureActive() {
    if (_finished) {
      throw StateError('The Scanner session has already completed.');
    }
  }
}
