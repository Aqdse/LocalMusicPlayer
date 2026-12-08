import '../models/source_audio_file_record.dart';
import '../models/source_audio_file_scan_state_record.dart';

abstract interface class SourceAudioFilesRepository {
  Future<void> recordSeen({
    required String sourceId,
    required String audioFileId,
    required String locationId,
    required int seenAt,
    required String scanId,
    String? relativePath,
  });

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

  Future<int> markNotSeenAfterSuccessfulFullScan({
    required String sourceId,
    required String scanId,
  });
}
