
import '../models/track_metadata_record.dart';

abstract interface class TrackMetadataRepository {
  Future<TrackMetadataRecord?> getByTrackId(String trackId);

  Future<List<TrackMetadataRecord>> getByTrackIds(
    List<String> trackIds,
  );

  /// Replaces the complete user-managed metadata snapshot.
  ///
  /// Null values clear the corresponding fields.
  /// User values take precedence over embedded metadata.
  Future<void> replaceUserMetadata({
    required String trackId,
    required int updatedAt,
    String? title,
    int? year,
    String? genre,
    String? comment,
    String? artworkAssetId,
  });

  /// Applies a complete embedded metadata snapshot from an Audio File
  /// belonging to the specified Track.
  ///
  /// Existing user-managed values are preserved.
  /// Missing embedded values clear previous embedded values.
  Future<void> applyEmbeddedMetadata({
    required String trackId,
    required String sourceAudioFileId,
    required int updatedAt,
    String? title,
    int? year,
    String? genre,
    String? comment,
    String? artworkAssetId,
  });
}
