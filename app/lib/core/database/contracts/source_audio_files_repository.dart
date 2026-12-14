import '../models/source_audio_file_record.dart';
import '../models/source_audio_file_scan_state_record.dart';

abstract interface class SourceAudioFilesRepository {
  Future<List<SourceAudioFileRecord>> getForSource(String sourceId);

  Future<List<SourceAudioFileRecord>> getForAudioFile(String audioFileId);

  /// Finds the current scan association for a file URI within one source.
  ///
  /// Returns null if the source has no association with that current
  /// location. This is an addressable lookup and does not load all
  /// associations belonging to the source.
  Future<SourceAudioFileScanStateRecord?> getScanStateForLocation({
    required String sourceId,
    required String normalizedUri,
  });

  /// Persists physical discovery independently from file processing.
  ///
  /// Updates an existing association for the current normalized location to
  /// present and advances lastSeenAt without changing its successful
  /// lastScanId checkpoint. Returns false when the ScanRun is not running,
  /// belongs to another Source, or no current association matches.
  Future<bool> markDiscovered({
    required String scanId,
    required String sourceId,
    required String normalizedUri,
    required int observedAt,
  });
}
