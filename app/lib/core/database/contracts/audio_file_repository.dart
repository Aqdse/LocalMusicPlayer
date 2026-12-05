import '../models/audio_file_record.dart';

abstract interface class AudioFileRepository {
  Future<void> createAudioFile({
    required String audioFileId,
    required int createdAt,
    required int updatedAt,
    String? trackId,
    int? fileSize,
    int? modifiedAt,
    String? format,
    String? codec,
    int? durationMs,
    int? bitrate,
    int? sampleRate,
    int? channels,
    int? bitDepth,
  });

  Future<AudioFileRecord?> getById(String audioFileId);

  Future<List<AudioFileRecord>> getForTrack(String trackId);

  Future<List<AudioFileRecord>> getUnassigned();

  Future<bool> setFingerprint({
    required String audioFileId,
    required String fingerprintValue,
    required String fingerprintAlgorithm,
    required String fingerprintVersion,
    required int fingerprintedAt,
  });

  Future<bool> clearFingerprint(String audioFileId);

  /// Deletes the database record, not the physical audio file.
  ///
  /// Returns false when the Audio File does not exist.
  /// The operation may fail if database constraints prevent deletion.
  Future<bool> deleteAudioFile(String audioFileId);
}
