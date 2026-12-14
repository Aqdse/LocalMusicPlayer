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
  /// Records a normalized URI in the current enumeration attempt's
  /// observation set, even before its Source association has been registered.
  /// If a current association already exists, it is also marked present and
  /// lastSeenAt is advanced without changing its successful lastScanId.
  /// Returns false when the ScanRun is not running or belongs to another
  /// Source.
  Future<bool> markDiscovered({
    required String scanId,
    required String sourceId,
    required String normalizedUri,
    required int observedAt,
  });
}
