import '../contracts/track_audio_file_segment_repository.dart';
import '../models/track_audio_file_segment_record.dart';
import '../schema_v6_database.dart';
import 'track_audio_file_segments_dao.dart';

/// v6 repository implementation, isolated from the v5 application database.
class DriftTrackAudioFileSegmentRepository
    implements TrackAudioFileSegmentRepository {
  DriftTrackAudioFileSegmentRepository(this._dao);

  final TrackAudioFileSegmentsDao _dao;

  @override
  Future<TrackAudioFileSegmentRecord?> getById(String segmentId) async {
    final row = await _dao.getById(segmentId);
    return row == null ? null : _toRecord(row);
  }

  @override
  Future<List<TrackAudioFileSegmentRecord>> getActiveForTrack(
    String trackId,
  ) async {
    final rows = await _dao.getActiveForTrack(trackId);
    return rows.map(_toRecord).toList(growable: false);
  }

  @override
  Future<List<TrackAudioFileSegmentRecord>> getActiveForAudioFile(
    String audioFileId,
  ) async {
    final rows = await _dao.getActiveForAudioFile(audioFileId);
    return rows.map(_toRecord).toList(growable: false);
  }

  @override
  Future<void> createSegment({
    required String segmentId,
    required String trackId,
    required String audioFileId,
    required String? cueSheetTrackId,
    required int? startSample,
    required int? endSample,
    required int createdAt,
  }) async {
    await _dao.createSegment(
      segmentId: segmentId,
      trackId: trackId,
      audioFileId: audioFileId,
      cueSheetTrackId: cueSheetTrackId,
      startSample: startSample,
      endSample: endSample,
      createdAt: createdAt,
    );
  }

  @override
  Future<bool> setActive({
    required String segmentId,
    required bool isActive,
  }) async {
    return await _dao.setActive(
          segmentId: segmentId,
          isActive: isActive,
        ) >
        0;
  }

  TrackAudioFileSegmentRecord _toRecord(TrackAudioFileSegment row) {
    return TrackAudioFileSegmentRecord(
      segmentId: row.segmentId,
      trackId: row.trackId,
      audioFileId: row.audioFileId,
      cueSheetTrackId: row.cueSheetTrackId,
      startSample: row.startSample,
      endSample: row.endSample,
      isActive: row.isActive == 1,
      createdAt: row.createdAt,
    );
  }
}
