import '../contracts/track_metadata_repository.dart';
import '../daos/track_metadata_dao.dart';
import '../database.dart';
import '../models/track_metadata_record.dart';

class DriftTrackMetadataRepository implements TrackMetadataRepository {
  DriftTrackMetadataRepository(this._dao);

  final TrackMetadataDao _dao;

  @override
  Future<TrackMetadataRecord?> getByTrackId(String trackId) async {
    final metadata = await _dao.getByTrackId(trackId);
    return metadata == null ? null : _toRecord(metadata);
  }

  @override
  Future<List<TrackMetadataRecord>> getByTrackIds(List<String> trackIds) async {
    final metadata = await _dao.getByTrackIds(trackIds);
    return metadata.map(_toRecord).toList(growable: false);
  }

  @override
  Future<void> replaceUserMetadata({
    required String trackId,
    required int updatedAt,
    String? title,
    int? year,
    String? genre,
    String? comment,
    String? artworkAssetId,
  }) async {
    await _dao.replaceUserMetadata(
      trackId: trackId,
      updatedAt: updatedAt,
      title: title,
      year: year,
      genre: genre,
      comment: comment,
      artworkAssetId: artworkAssetId,
    );
  }

  @override
  Future<void> applyEmbeddedMetadata({
    required String trackId,
    required String sourceAudioFileId,
    required int updatedAt,
    String? title,
    int? year,
    String? genre,
    String? comment,
    String? artworkAssetId,
  }) async {
    await _dao.applyEmbeddedMetadata(
      trackId: trackId,
      sourceAudioFileId: sourceAudioFileId,
      updatedAt: updatedAt,
      title: title,
      year: year,
      genre: genre,
      comment: comment,
      artworkAssetId: artworkAssetId,
    );
  }

  TrackMetadataRecord _toRecord(TrackMetadataData metadata) {
    return TrackMetadataRecord(
      trackId: metadata.trackId,
      title: metadata.title,
      titleOrigin: _parseOrigin(metadata.titleOrigin),
      titleSourceAudioFileId: metadata.titleSourceAudioFileId,
      year: metadata.year,
      yearOrigin: _parseOrigin(metadata.yearOrigin),
      yearSourceAudioFileId: metadata.yearSourceAudioFileId,
      genre: metadata.genre,
      genreOrigin: _parseOrigin(metadata.genreOrigin),
      genreSourceAudioFileId: metadata.genreSourceAudioFileId,
      comment: metadata.comment,
      commentOrigin: _parseOrigin(metadata.commentOrigin),
      commentSourceAudioFileId: metadata.commentSourceAudioFileId,
      artworkAssetId: metadata.artworkAssetId,
      artworkOrigin: _parseOrigin(metadata.artworkOrigin),
      artworkSourceAudioFileId: metadata.artworkSourceAudioFileId,
      updatedAt: metadata.updatedAt,
    );
  }

  MetadataOrigin? _parseOrigin(String? origin) {
    return switch (origin) {
      'user' => MetadataOrigin.user,
      'embedded' => MetadataOrigin.embedded,
      null => null,
      _ => throw StateError('Unknown metadata origin: $origin'),
    };
  }
}
