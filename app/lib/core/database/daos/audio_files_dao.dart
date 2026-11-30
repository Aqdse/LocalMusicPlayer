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
