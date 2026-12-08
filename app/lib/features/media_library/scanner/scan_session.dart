import 'scan_event.dart';
import 'scan_result.dart';

/// Handle to one active or recently completed Scanner operation.
///
/// The event stream is broadcast so presentation and diagnostics consumers
/// may listen independently. The result Future completes exactly once when
/// the operation reaches a terminal state or is paused.
abstract interface class ScanSession {
  /// Stable ScanRun ID allocated for a new scan or reused when resuming.
  String get scanId;

  /// Progress and issue events for this operation.
  ///
  /// The stream is broadcast. Each new listener first receives the latest
  /// progress snapshot, then live events. Earlier issue events are not replayed.
  /// The stream closes after the operation has stopped and its final progress
  /// event has been emitted. The final outcome is available through [result].
  Stream<ScanEvent> get events;

  /// Completes with the operation's final outcome.
  ///
  /// A pause completes the current session with [ScanOutcome.paused]. Resuming
  /// creates a new session for the same ScanRun ID.
  Future<ScanResult> get result;

  /// Requests cooperative pause.
  ///
  /// Returns true when the request was accepted. The result Future completes
  /// only after any in-flight per-file registration has reached a safe
  /// boundary and the ScanRun has been persisted as paused.
  Future<bool> pause();

  /// Requests cancellation.
  ///
  /// Returns true when the request was accepted. Already committed
  /// registrations are preserved; Full Scan reconciliation is never performed
  /// for a cancelled session.
  Future<bool> cancel();
}
