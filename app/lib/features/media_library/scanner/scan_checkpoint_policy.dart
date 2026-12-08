import '../../../core/database/models/source_audio_file_scan_state_record.dart';
import '../../../core/storage/storage_file_entry.dart';

/// Decides whether a previously registered file can be skipped on resume.
///
/// A checkpoint is reusable only within the same ScanRun and only when both
/// the persisted and current size/modification-time signatures are complete
/// and identical. Missing metadata always causes reprocessing.
final class ScanCheckpointPolicy {
  const ScanCheckpointPolicy();

  bool shouldSkip({
    required String scanId,
    required StorageFileEntry entry,
    required SourceAudioFileScanStateRecord? checkpoint,
  }) {
    if (checkpoint == null || checkpoint.lastScanId != scanId) {
      return false;
    }

    final currentSize = entry.sizeBytes;
    final currentModifiedAt = entry.modifiedAt;
    final previousSize = checkpoint.fileSize;
    final previousModifiedAt = checkpoint.modifiedAt;

    if (currentSize == null ||
        currentModifiedAt == null ||
        previousSize == null ||
        previousModifiedAt == null) {
      return false;
    }

    return currentSize == previousSize &&
        currentModifiedAt == previousModifiedAt;
  }
}
