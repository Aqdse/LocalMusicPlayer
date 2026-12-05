
import '../models/audio_file_metadata_record.dart';

abstract interface class AudioFileMetadataRepository {
  /// Inserts or replaces the complete metadata snapshot.
  ///
  /// Null values clear previously stored properties.
  /// The physical Audio File is not modified.
  Future<void> upsertMetadata({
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
  });

  Future<AudioFileMetadataRecord?> getByAudioFileId(String audioFileId);

  Future<List<AudioFileMetadataRecord>> getByAudioFileIds(
    List<String> audioFileIds,
  );

  /// Deletes only the metadata record.
  /// Returns false if no metadata record existed.
  Future<bool> deleteByAudioFileId(String audioFileId);
}
