import 'scan_progress.dart';

/// Events emitted by a running Scanner operation.
sealed class ScanEvent {
  const ScanEvent();
}

/// A lifecycle transition or counter update produced a new snapshot.
final class ScanProgressChanged extends ScanEvent {
  const ScanProgressChanged(this.progress);

  final ScanProgress progress;
}

/// A non-fatal or fatal issue encountered while scanning.
///
/// The code is stable and platform-neutral. Raw exceptions, stack traces and
/// platform paths are deliberately not part of this public event.
final class ScanIssueOccurred extends ScanEvent {
  const ScanIssueOccurred(this.code);

  final ScanIssueCode code;
}

enum ScanIssueCode {
  sourceUnavailable,
  accessDenied,
  enumerationPartial,
  enumerationFailed,
  fileMetadataUnavailable,
  fileProcessingFailed,
  trackIdentityFailed,
  registrationRejected,
  registrationConflict,
  persistenceFailed,
  unexpected,
}
