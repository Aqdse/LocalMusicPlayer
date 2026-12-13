import '../models/v6_audio_file_record.dart';

/// Persistence contract for physical AudioFile records in schema v6.
///
/// AudioFiles have no Track ID. Logical Track association is represented
/// exclusively by TrackAudioFileSegment records.
abstract interface class V6AudioFileRepository {
  Future<void> createAudioFile({
    required String audioFileId,
    required int createdAt,
    required int updatedAt,
    int? fileSize,
    int? modifiedAt,
    String? format,
    String? codec,
    int? durationMs,
    int? bitrate,
    int? sampleRate,
    int? totalSamples,
    int? channels,
    int? bitDepth,
  });

  Future<V6AudioFileRecord?> getById(String audioFileId);

  Future<List<V6AudioFileRecord>> getAll();

  Future<bool> updateTechnicalProperties({
    required String audioFileId,
    required int? fileSize,
    required int? modifiedAt,
    required String? format,
    required String? codec,
    required int? durationMs,
    required int? bitrate,
    required int? sampleRate,
    required int? totalSamples,
    required int? channels,
    required int? bitDepth,
    required int updatedAt,
  });

  Future<List<V6AudioFileRecord>> findByFingerprint({
    required String fingerprintValue,
    required String fingerprintAlgorithm,
    required String fingerprintVersion,
  });

  Future<bool> setFingerprint({
    required String audioFileId,
    required String fingerprintValue,
    required String fingerprintAlgorithm,
    required String fingerprintVersion,
    required int fingerprintedAt,
  });

  Future<bool> clearFingerprint(String audioFileId);

  /// Deletes the database row only; never deletes the physical file.
  Future<bool> deleteAudioFile(String audioFileId);
}
