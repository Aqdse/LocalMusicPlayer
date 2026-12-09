/// Synchronous in-memory guard that allows at most one active scan per Source.
///
/// The registry is intentionally small and contains no persistence or session
/// lifecycle logic. A Scanner must acquire the Source before its first await
/// and release it only after the ScanRun has reached a persisted stopped state.
final class ScanSourceSessionRegistry {
  final Map<String, String> _activeScanIdsBySource = <String, String>{};

  /// Attempts to reserve [sourceId] for [scanId].
  ///
  /// Returns false when any scan already owns the Source. Re-acquiring with
  /// the same scan ID is also rejected; a resumed run must first release the
  /// previous session's lease after its pause was persisted.
  bool tryAcquire({
    required String sourceId,
    required String scanId,
  }) {
    if (sourceId.isEmpty || scanId.isEmpty) {
      throw ArgumentError('Source ID and Scan ID must not be empty.');
    }
    if (_activeScanIdsBySource.containsKey(sourceId)) return false;
    _activeScanIdsBySource[sourceId] = scanId;
    return true;
  }

  /// Releases the lease only when [scanId] is still its owner.
  ///
  /// This prevents a late completion callback from an older session from
  /// releasing a newer session's reservation.
  bool release({
    required String sourceId,
    required String scanId,
  }) {
    if (_activeScanIdsBySource[sourceId] != scanId) return false;
    _activeScanIdsBySource.remove(sourceId);
    return true;
  }

  /// Returns the active ScanRun ID for [sourceId], or null when it is free.
  String? activeScanIdForSource(String sourceId) =>
      _activeScanIdsBySource[sourceId];

  bool isSourceActive(String sourceId) =>
      _activeScanIdsBySource.containsKey(sourceId);
}
