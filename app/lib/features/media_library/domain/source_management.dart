import 'source_management_models.dart';

/// Coordinates user-selected Music Sources and their persisted access state.
///
/// This contract does not expose Database or Storage implementation details.
abstract interface class SourceManagement {
  /// Returns all non-deleted Sources, including user-disabled Sources.
  Future<List<MediaLibrarySource>> getSources();

  /// Opens the platform folder picker and registers the selected Source.
  Future<SourceAddResult> addFolderSource();

  /// Opens the platform single-file picker and registers the selected Source.
  Future<SourceAddResult> addSingleFileSource();

  /// Reselects a resource for an existing Source.
  ///
  /// Confirmed identity updates the existing Source. A different identity
  /// creates a new Source and leaves the old Source unchanged. Unknown
  /// identity never changes persisted data.
  Future<SourceRepickResult> repickSource(String sourceId);

  /// Attempts to restore access using the Source's persisted platform data.
  ///
  /// Returns null when the Source does not exist or has been deleted.
  Future<MediaLibrarySource?> restoreAccess(String sourceId);

  /// Enables or disables an active Source without deleting its history.
  Future<bool> setEnabled({required String sourceId, required bool enabled});

  /// Removes a Source from the active library without deleting physical files.
  Future<bool> removeSource(String sourceId);
}
