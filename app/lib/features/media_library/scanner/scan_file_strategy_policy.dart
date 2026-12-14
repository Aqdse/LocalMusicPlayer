import '../../../core/database/models/source_audio_file_scan_state_record.dart';
import '../../../core/storage/storage_file_entry.dart';
import 'scan_request.dart';

enum ScanFileDecision {
  process,
  skipKnownLight,
  skipKnownUnchangedIncremental,
}

/// Applies the cross-run file selection rules for Light and Incremental.
///
/// Full Scan intentionally always processes a discovered file here. Its
/// same-ScanRun resume checkpoint is evaluated separately by
/// `ScanCheckpointPolicy`.
final class ScanFileStrategyPolicy {
  const ScanFileStrategyPolicy();

  ScanFileDecision decide({
    required ScanMode mode,
    required StorageFileEntry entry,
    required SourceAudioFileScanStateRecord? knownState,
  }) {
    if (knownState == null) return ScanFileDecision.process;

    return switch (mode) {
      ScanMode.automatic => throw StateError(
          'Automatic ScanMode must be resolved before file selection.'),
      ScanMode.light => ScanFileDecision.skipKnownLight,
      ScanMode.incremental => _incrementalDecision(entry, knownState),
      ScanMode.full => ScanFileDecision.process,
    };
  }

  ScanFileDecision _incrementalDecision(
    StorageFileEntry entry,
    SourceAudioFileScanStateRecord knownState,
  ) {
    // A matching signature is skippable only when it belongs to a
    // successfully processed observation. Registration failures and metadata
    // errors clear lastScanId even though cheap file attributes may be saved.
    if (knownState.lastScanId == null) return ScanFileDecision.process;

    final currentSize = entry.sizeBytes;
    final currentModifiedAt = entry.modifiedAt;
    final previousSize = knownState.fileSize;
    final previousModifiedAt = knownState.modifiedAt;

    if (currentSize == null ||
        currentModifiedAt == null ||
        previousSize == null ||
        previousModifiedAt == null) {
      return ScanFileDecision.process;
    }

    if (currentSize == previousSize &&
        currentModifiedAt == previousModifiedAt) {
      return ScanFileDecision.skipKnownUnchangedIncremental;
    }

    return ScanFileDecision.process;
  }
}
