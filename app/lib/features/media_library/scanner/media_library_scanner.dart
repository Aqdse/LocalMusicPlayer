import 'scan_progress.dart';
import 'scan_request.dart';
import 'scan_session.dart';

/// Public entry point for starting and resuming Media Library scans.
///
/// Implementations serialize operations per Source and must not run two
/// sessions concurrently for the same Source.
abstract interface class MediaLibraryScanner {
  /// Starts a new ScanRun for [request].
  ///
  /// The returned session is available immediately. Validation and scanning
  /// proceed asynchronously and are reported through its events and result.
  /// A Source that already has an active session must not receive a second
  /// concurrent run.
  ScanSession start(ScanRequest request);

  /// Resumes an existing paused ScanRun using the same persisted ScanRun ID.
  ///
  /// The Source and its Storage access must be revalidated before enumeration.
  /// A ScanRun that is not paused cannot be resumed.
  ///
  /// The Future completes after the paused ScanRun has been loaded and its
  /// Source lease has been acquired; scanning then continues asynchronously.
  Future<ScanSession> resume(String scanId);

  /// Returns persisted paused runs for a Source, newest first.
  ///
  /// This lets presentation restore Resume actions after application restart;
  /// paused ScanRuns are durable state, not session-local UI state.
  Future<List<ScanProgress>> getPausedRunsForSource(String sourceId);
}
