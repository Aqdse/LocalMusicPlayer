import 'package:drift/drift.dart';

import '../schema_v6_database.dart';

/// Generated row type exposed to the isolated v6 repository layer.
typedef V6AudioFileRow = AudioFile;

/// CRUD operations for schema v6 AudioFiles.
///
/// This DAO deliberately has no Track assignment methods. Track relationships
/// are represented by track_audio_file_segments.
class V6AudioFilesDao extends DatabaseAccessor<SchemaV6Database> {
  V6AudioFilesDao(super.attachedDatabase);

  Future<int> createAudioFile({
    required String audioFileId,
    required int createdAt,
    required int updatedAt,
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
  }) {
    return attachedDatabase.into(attachedDatabase.audioFiles).insert(
      AudioFilesCompanion.insert(
        audioFileId: audioFileId,
        fileSize: Value(fileSize),
        modifiedAt: Value(modifiedAt),
        format: Value(format),
        codec: Value(codec),
        durationMs: Value(durationMs),
        bitrate: Value(bitrate),
        sampleRate: Value(sampleRate),
        totalSamples: Value(totalSamples),
        channels: Value(channels),
        bitDepth: Value(bitDepth),
        createdAt: createdAt,
        updatedAt: updatedAt,
      ),
    );
  }

  Future<AudioFile?> getById(String audioFileId) {
    return (attachedDatabase.select(attachedDatabase.audioFiles)
          ..where((row) => row.audioFileId.equals(audioFileId)))
        .getSingleOrNull();
  }

  Future<List<AudioFile>> getAll() {
    return (attachedDatabase.select(attachedDatabase.audioFiles)
          ..orderBy([
            (row) => OrderingTerm.asc(row.createdAt),
            (row) => OrderingTerm.asc(row.audioFileId),
          ]))
        .get();
  }

  Future<int> updateTechnicalProperties({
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
  }) {
    return (attachedDatabase.update(attachedDatabase.audioFiles)
          ..where((row) => row.audioFileId.equals(audioFileId)))
        .write(
      AudioFilesCompanion(
        fileSize: Value(fileSize),
        modifiedAt: Value(modifiedAt),
        format: Value(format),
        codec: Value(codec),
        durationMs: Value(durationMs),
        bitrate: Value(bitrate),
        sampleRate: Value(sampleRate),
        totalSamples: Value(totalSamples),
        channels: Value(channels),
        bitDepth: Value(bitDepth),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<List<AudioFile>> findByFingerprint({
    required String fingerprintValue,
    required String fingerprintAlgorithm,
    required String fingerprintVersion,
  }) {
    return (attachedDatabase.select(attachedDatabase.audioFiles)
          ..where(
            (row) =>
                row.fingerprintValue.equals(fingerprintValue) &
                row.fingerprintAlgorithm.equals(fingerprintAlgorithm) &
                row.fingerprintVersion.equals(fingerprintVersion),
          )
          ..orderBy([
            (row) => OrderingTerm.asc(row.createdAt),
            (row) => OrderingTerm.asc(row.audioFileId),
          ]))
        .get();
  }

  Future<int> setFingerprint({
    required String audioFileId,
    required String fingerprintValue,
    required String fingerprintAlgorithm,
    required String fingerprintVersion,
    required int fingerprintedAt,
  }) {
    return (attachedDatabase.update(attachedDatabase.audioFiles)
          ..where((row) => row.audioFileId.equals(audioFileId)))
        .write(
      AudioFilesCompanion(
        fingerprintValue: Value(fingerprintValue),
        fingerprintAlgorithm: Value(fingerprintAlgorithm),
        fingerprintVersion: Value(fingerprintVersion),
        fingerprintedAt: Value(fingerprintedAt),
      ),
    );
  }

  Future<int> clearFingerprint(String audioFileId) {
    return (attachedDatabase.update(attachedDatabase.audioFiles)
          ..where((row) => row.audioFileId.equals(audioFileId)))
        .write(
      const AudioFilesCompanion(
        fingerprintValue: Value(null),
        fingerprintAlgorithm: Value(null),
        fingerprintVersion: Value(null),
        fingerprintedAt: Value(null),
      ),
    );
  }

  Future<int> deleteAudioFile(String audioFileId) {
    return (attachedDatabase.delete(attachedDatabase.audioFiles)
          ..where((row) => row.audioFileId.equals(audioFileId)))
        .go();
  }
}
