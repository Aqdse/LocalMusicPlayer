import 'package:drift/drift.dart';

import '../database.dart';

class AudioFileMetadataDao extends DatabaseAccessor<AppDatabase> {
  AudioFileMetadataDao(super.attachedDatabase);

  /// Inserts or replaces metadata read from an Audio File Object.
  ///
  /// Re-reading the file replaces the previous metadata snapshot,
  /// including nullable fields that are now absent.
  ///
  /// This operation does not modify the physical audio file.
  Future<int> upsertMetadata({
    required String audioFileId,
    required int readAt,
    String? title,
    String? artist,
    String? album,
    int? trackNumber,
    int? trackTotal,
    int? year,
    String? artworkAssetId,
    String? coverMimeType,
    String? coverType,
    String? extraMetadataJson,
  }) {
    return attachedDatabase
        .into(attachedDatabase.audioFileMetadata)
        .insertOnConflictUpdate(
          AudioFileMetadataCompanion.insert(
            audioFileId: audioFileId,
            title: Value(title),
            artist: Value(artist),
            album: Value(album),
            trackNumber: Value(trackNumber),
            trackTotal: Value(trackTotal),
            year: Value(year),
            artworkAssetId: Value(artworkAssetId),
            coverMimeType: Value(coverMimeType),
            coverType: Value(coverType),
            extraMetadataJson: Value(extraMetadataJson),
            readAt: readAt,
          ),
        );
  }

  /// Returns metadata for an Audio File Object,
  /// or null if no metadata record exists.
  Future<AudioFileMetadataData?> getByAudioFileId(String audioFileId) {
    return (attachedDatabase.select(attachedDatabase.audioFileMetadata)
          ..where((metadata) => metadata.audioFileId.equals(audioFileId)))
        .getSingleOrNull();
  }

  /// Returns metadata records for the supplied Audio Files in one query.
  ///
  /// Audio Files without metadata records are omitted.
  /// Returns an empty list without querying the database when
  /// [audioFileIds] is empty.
  Future<List<AudioFileMetadataData>> getByAudioFileIds(
    List<String> audioFileIds,
  ) {
    if (audioFileIds.isEmpty) {
      return Future.value(const []);
    }

    return (attachedDatabase.select(
      attachedDatabase.audioFileMetadata,
    )..where((metadata) => metadata.audioFileId.isIn(audioFileIds))).get();
  }

  /// Deletes metadata for an Audio File Object.
  ///
  /// Returns false if no metadata record existed.
  ///
  /// This operation does not delete the Audio File Object
  /// or modify the physical audio file.
  Future<bool> deleteByAudioFileId(String audioFileId) async {
    final deletedCount = await (attachedDatabase.delete(
      attachedDatabase.audioFileMetadata,
    )..where((metadata) => metadata.audioFileId.equals(audioFileId))).go();

    return deletedCount > 0;
  }
}
