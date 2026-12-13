import '../contracts/v6_audio_file_lookup_repository.dart';
import '../models/v6_audio_file_lookup.dart';
import 'v6_audio_file_lookup_dao.dart';

/// Public adapter for read-only v6 Scanner lookup operations.
class DriftV6AudioFileLookupRepository
    implements V6AudioFileLookupRepository {
  DriftV6AudioFileLookupRepository(this._dao);

  final V6AudioFileLookupDao _dao;

  @override
  Future<V6CurrentAudioFileLocation?> findCurrentByNormalizedUri(
    String normalizedUri,
  ) {
    return _dao.findCurrentByNormalizedUri(normalizedUri);
  }

  @override
  Future<V6CurrentAudioFileLocation?> findCurrentForAudioFile(
    String audioFileId,
  ) {
    return _dao.findCurrentForAudioFile(audioFileId);
  }

  @override
  Future<V6SourceAudioFileLocation?> findCurrentForSourceLocation({
    required String sourceId,
    required String normalizedUri,
  }) {
    return _dao.findCurrentForSourceLocation(
      sourceId: sourceId,
      normalizedUri: normalizedUri,
    );
  }

  @override
  Future<List<V6ActiveTrackAudioFileSegment>> getActiveSegmentsForAudioFile(
    String audioFileId,
  ) {
    return _dao.getActiveSegmentsForAudioFile(audioFileId);
  }
}
