import '../models/source_audio_file_record.dart';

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

  Future<int> markNotSeenAfterSuccessfulFullScan({
    required String sourceId,
    required String scanId,
  });
}
