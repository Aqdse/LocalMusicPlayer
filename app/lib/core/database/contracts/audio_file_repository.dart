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

  /// Assigns an Audio File to an existing Track or clears its assignment.
  ///
  /// Returns false if the Audio File does not exist.
  /// Assigning a non-existing Track fails through database constraints.
  Future<bool> setTrack({
    required String audioFileId,
    required String? trackId,
    required int updatedAt,
  });

  /// Replaces all technical properties of an Audio File.
  ///
  /// Null values clear the corresponding properties.
  /// Fingerprint data and creation time remain unchanged.
  ///
  /// Returns false if the Audio File does not exist.
  Future<bool> updateTechnicalProperties({
    required String audioFileId,
    required int? fileSize,
    required int? modifiedAt,
    required String? format,
    required String? codec,
    required int? durationMs,
    required int? bitrate,
    required int? sampleRate,
    required int? channels,
    required int? bitDepth,
    required int updatedAt,
  });

  /// Finds Audio Files with an exact fingerprint match.
  ///
  /// Value, algorithm and version must all match.
  /// An empty list means no matching Audio Files were found.
  /// This operation does not merge or modify records.
  Future<List<AudioFileRecord>> findByFingerprint({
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

  /// Deletes the database record, not the physical audio file.
  ///
  /// Returns false when the Audio File does not exist.
  /// The operation may fail if database constraints prevent deletion.
  Future<bool> deleteAudioFile(String audioFileId);
}
