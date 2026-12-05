import '../contracts/audio_file_metadata_repository.dart';
import '../daos/audio_file_metadata_dao.dart';
import '../database.dart';
import '../models/audio_file_metadata_record.dart';

class DriftAudioFileMetadataRepository implements AudioFileMetadataRepository {
  DriftAudioFileMetadataRepository(this._dao);

  final AudioFileMetadataDao _dao;

  @override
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
  }) async {
    await _dao.upsertMetadata(
      audioFileId: audioFileId,
      readAt: readAt,
      title: title,
      artist: artist,
      album: album,
      trackNumber: trackNumber,
      trackTotal: trackTotal,
      year: year,
      artworkAssetId: artworkAssetId,
      coverMimeType: coverMimeType,
      coverType: coverType,
      extraMetadataJson: extraMetadataJson,
    );
  }

  @override
  Future<AudioFileMetadataRecord?> getByAudioFileId(String audioFileId) async {
    final metadata = await _dao.getByAudioFileId(audioFileId);

    return metadata == null ? null : _toRecord(metadata);
  }

  @override
  Future<List<AudioFileMetadataRecord>> getByAudioFileIds(
    List<String> audioFileIds,
  ) async {
    final metadata = await _dao.getByAudioFileIds(audioFileIds);
    return metadata.map(_toRecord).toList(growable: false);
  }

  @override
  Future<bool> deleteByAudioFileId(String audioFileId) {
    return _dao.deleteByAudioFileId(audioFileId);
  }

  AudioFileMetadataRecord _toRecord(AudioFileMetadataData metadata) {
    return AudioFileMetadataRecord(
      audioFileId: metadata.audioFileId,
      title: metadata.title,
      artist: metadata.artist,
      album: metadata.album,
      trackNumber: metadata.trackNumber,
      trackTotal: metadata.trackTotal,
      year: metadata.year,
      artworkAssetId: metadata.artworkAssetId,
      coverMimeType: metadata.coverMimeType,
      coverType: metadata.coverType,
      extraMetadataJson: metadata.extraMetadataJson,
      readAt: metadata.readAt,
    );
  }
}
