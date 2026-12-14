import '../contracts/source_audio_files_repository.dart';
import '../daos/source_audio_files_dao.dart';
import '../database.dart';
import '../models/source_audio_file_record.dart';
import '../models/source_audio_file_scan_state_record.dart';

class DriftSourceAudioFilesRepository implements SourceAudioFilesRepository {
  DriftSourceAudioFilesRepository(this._sourceAudioFilesDao);

  final SourceAudioFilesDao _sourceAudioFilesDao;

  @override
  Future<List<SourceAudioFileRecord>> getForSource(String sourceId) async {
    final records = await _sourceAudioFilesDao.getForSource(sourceId);
    return records.map(_toRecord).toList(growable: false);
  }

  @override
  Future<List<SourceAudioFileRecord>> getForAudioFile(
    String audioFileId,
  ) async {
    final records = await _sourceAudioFilesDao.getForAudioFile(audioFileId);
    return records.map(_toRecord).toList(growable: false);
  }

  @override
  Future<SourceAudioFileScanStateRecord?> getScanStateForLocation({
    required String sourceId,
    required String normalizedUri,
  }) {
    return _sourceAudioFilesDao.getScanStateForLocation(
      sourceId: sourceId,
      normalizedUri: normalizedUri,
    );
  }

  @override
  Future<bool> markDiscovered({
    required String scanId,
    required String sourceId,
    required String normalizedUri,
    required int observedAt,
  }) async {
    final updatedRows = await _sourceAudioFilesDao.markDiscovered(
      scanId: scanId,
      sourceId: sourceId,
      normalizedUri: normalizedUri,
      observedAt: observedAt,
    );
    return updatedRows > 0;
  }

  SourceAudioFileRecord _toRecord(SourceAudioFile record) {
    return SourceAudioFileRecord(
      sourceId: record.sourceId,
      audioFileId: record.audioFileId,
      locationId: record.locationId,
      relativePath: record.relativePath,
      firstSeenAt: record.firstSeenAt,
      lastSeenAt: record.lastSeenAt,
      lastScanId: record.lastScanId,
      presenceStatus: _presenceStatusFromString(record.presenceStatus),
    );
  }

  SourceAudioFilePresenceStatus _presenceStatusFromString(String status) {
    return switch (status) {
      'present' => SourceAudioFilePresenceStatus.present,
      'not_seen' => SourceAudioFilePresenceStatus.notSeen,
      'unknown' => SourceAudioFilePresenceStatus.unknown,
      _ => throw StateError(
        'Unknown source audio file presence status: $status',
      ),
    };
  }
}
