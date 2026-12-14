/// Describes a user-requested scan of one persisted Source.
///
/// This is a Media Library model and deliberately does not expose database
/// records or Storage platform-specific resource types.
enum ScanMode { automatic, light, incremental, full }

final class ScanRequest {
  const ScanRequest({
    required this.sourceId,
    required this.mode,
  });

  /// ID of the existing Source to scan.
  final String sourceId;

  /// Requested coverage/update mode.
  final ScanMode mode;

  /// Creates a request whose strategy is selected from persisted Source state.
  const ScanRequest.automatic({required this.sourceId})
      : mode = ScanMode.automatic;
}
