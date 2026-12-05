import 'package:drift/drift.dart';

import '../database.dart';

class AudioFilesDao extends DatabaseAccessor<AppDatabase> {
  AudioFilesDao(super.attachedDatabase);

  /// Registers an Audio File Object in the database.
  ///
  /// This operation does not create, copy, move or modify
  /// the physical audio file.
  ///
  /// [trackId] may be null when the associated Track is not
  /// known yet. When provided, it must reference an existing Track.
  Future<int> createAudioFile({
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
  }) {
    return attachedDatabase
        .into(attachedDatabase.audioFiles)
        .insert(
          AudioFilesCompanion.insert(
            audioFileId: audioFileId,
            trackId: Value(trackId),
            fileSize: Value(fileSize),
            modifiedAt: Value(modifiedAt),
            format: Value(format),
            codec: Value(codec),
            durationMs: Value(durationMs),
            bitrate: Value(bitrate),
            sampleRate: Value(sampleRate),
            channels: Value(channels),
            bitDepth: Value(bitDepth),
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
        );
  }

  /// Assigns an Audio File Object to an existing Track,
  /// or removes its Track assignment when [trackId] is null.
  ///
  /// Returns 1 if the Audio File Object exists, otherwise 0.
  /// Assigning a non-existing Track fails through database constraints.
  Future<int> setTrack({
    required String audioFileId,
    required String? trackId,
    required int updatedAt,
  }) {
    return (attachedDatabase.update(
      attachedDatabase.audioFiles,
    )..where((audioFile) => audioFile.audioFileId.equals(audioFileId))).write(
      AudioFilesCompanion(trackId: Value(trackId), updatedAt: Value(updatedAt)),
    );
  }

  /// Replaces all technical properties of an Audio File Object.
  ///
  /// Null values clear the corresponding stored properties.
  /// Fingerprint data and creation time are not modified.
  ///
  /// Returns 1 if the Audio File Object exists, otherwise 0.
  Future<int> updateTechnicalProperties({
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
  }) {
    return (attachedDatabase.update(
      attachedDatabase.audioFiles,
    )..where((audioFile) => audioFile.audioFileId.equals(audioFileId))).write(
      AudioFilesCompanion(
        fileSize: Value(fileSize),
        modifiedAt: Value(modifiedAt),
        format: Value(format),
        codec: Value(codec),
        durationMs: Value(durationMs),
        bitrate: Value(bitrate),
        sampleRate: Value(sampleRate),
        channels: Value(channels),
        bitDepth: Value(bitDepth),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  /// Finds Audio File Objects with an exact fingerprint match.
  ///
  /// All three fingerprint components must match:
  /// value, algorithm and version.
  ///
  /// Results are ordered by creation time and Audio File ID.
  /// This operation does not merge or modify any records.
  Future<List<AudioFile>> findByFingerprint({
    required String fingerprintValue,
    required String fingerprintAlgorithm,
    required String fingerprintVersion,
  }) {
    return (attachedDatabase.select(attachedDatabase.audioFiles)
          ..where(
            (audioFile) =>
                audioFile.fingerprintValue.equals(fingerprintValue) &
                audioFile.fingerprintAlgorithm.equals(fingerprintAlgorithm) &
                audioFile.fingerprintVersion.equals(fingerprintVersion),
          )
          ..orderBy([
            (audioFile) => OrderingTerm.asc(audioFile.createdAt),
            (audioFile) => OrderingTerm.asc(audioFile.audioFileId),
          ]))
        .get();
  }

  /// Sets or replaces the complete fingerprint of an Audio File Object.
  ///
  /// Fingerprint calculation is handled outside Local Database.
  /// All fingerprint fields are written together.
  ///
  /// Returns 1 if the Audio File Object exists, otherwise 0.
  Future<int> setFingerprint({
    required String audioFileId,
    required String fingerprintValue,
    required String fingerprintAlgorithm,
    required String fingerprintVersion,
    required int fingerprintedAt,
  }) {
    return (attachedDatabase.update(
      attachedDatabase.audioFiles,
    )..where((audioFile) => audioFile.audioFileId.equals(audioFileId))).write(
      AudioFilesCompanion(
        fingerprintValue: Value(fingerprintValue),
        fingerprintAlgorithm: Value(fingerprintAlgorithm),
        fingerprintVersion: Value(fingerprintVersion),
        fingerprintedAt: Value(fingerprintedAt),
      ),
    );
  }

  /// Clears all fingerprint fields of an Audio File Object.
  ///
  /// Returns 1 if the Audio File Object exists, otherwise 0.
  Future<int> clearFingerprint(String audioFileId) {
    return (attachedDatabase.update(
      attachedDatabase.audioFiles,
    )..where((audioFile) => audioFile.audioFileId.equals(audioFileId))).write(
      const AudioFilesCompanion(
        fingerprintValue: Value(null),
        fingerprintAlgorithm: Value(null),
        fingerprintVersion: Value(null),
        fingerprintedAt: Value(null),
      ),
    );
  }

  /// Deletes an Audio File Object from the database.
  ///
  /// Related records are handled according to database foreign-key
  /// constraints and triggers.
  ///
  /// This operation does not delete the physical audio file.
  /// It does not delete the associated Track.
  ///
  /// Returns 1 if the Audio File Object was deleted, otherwise 0.
  ///
  /// The deletion may fail if the Audio File is still referenced
  /// by a playback preference, queue item or embedded Track metadata.
  Future<int> deleteAudioFile(String audioFileId) {
    return (attachedDatabase.delete(
      attachedDatabase.audioFiles,
    )..where((audioFile) => audioFile.audioFileId.equals(audioFileId))).go();
  }

  /// Returns an Audio File Object by its ID,
  /// or null if it does not exist.
  Future<AudioFile?> getById(String audioFileId) {
    return (attachedDatabase.select(attachedDatabase.audioFiles)
          ..where((audioFile) => audioFile.audioFileId.equals(audioFileId)))
        .getSingleOrNull();
  }

  /// Returns all Audio File Objects associated with a Track.
  ///
  /// A Track may have multiple physical audio files.
  Future<List<AudioFile>> getForTrack(String trackId) {
    return (attachedDatabase.select(attachedDatabase.audioFiles)
          ..where((audioFile) => audioFile.trackId.equals(trackId))
          ..orderBy([
            (audioFile) => OrderingTerm.asc(audioFile.createdAt),
            (audioFile) => OrderingTerm.asc(audioFile.audioFileId),
          ]))
        .get();
  }

  /// Returns Audio File Objects that have not yet been
  /// associated with a Track.
  ///
  /// These records may be processed later by Media Library.
  Future<List<AudioFile>> getUnassigned() {
    return (attachedDatabase.select(attachedDatabase.audioFiles)
          ..where((audioFile) => audioFile.trackId.isNull())
          ..orderBy([
            (audioFile) => OrderingTerm.asc(audioFile.createdAt),
            (audioFile) => OrderingTerm.asc(audioFile.audioFileId),
          ]))
        .get();
  }
}
