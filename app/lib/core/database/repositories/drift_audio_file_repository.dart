import '../contracts/audio_file_repository.dart';
import '../daos/audio_files_dao.dart';
import '../database.dart';
import '../models/audio_file_record.dart';

class DriftAudioFileRepository implements AudioFileRepository {
  DriftAudioFileRepository(this._audioFilesDao);

  final AudioFilesDao _audioFilesDao;

  @override
  Future<void> createAudioFile({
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
  }) async {
    await _audioFilesDao.createAudioFile(
      audioFileId: audioFileId,
      createdAt: createdAt,
      updatedAt: updatedAt,
      trackId: trackId,
      fileSize: fileSize,
      modifiedAt: modifiedAt,
      format: format,
      codec: codec,
      durationMs: durationMs,
      bitrate: bitrate,
      sampleRate: sampleRate,
      channels: channels,
      bitDepth: bitDepth,
    );
  }

  @override
  Future<AudioFileRecord?> getById(String audioFileId) async {
    final audioFile = await _audioFilesDao.getById(audioFileId);

    return audioFile == null ? null : _toRecord(audioFile);
  }

  @override
  Future<List<AudioFileRecord>> getForTrack(String trackId) async {
    final audioFiles = await _audioFilesDao.getForTrack(trackId);

    return audioFiles.map(_toRecord).toList(growable: false);
  }

  @override
  Future<List<AudioFileRecord>> getUnassigned() async {
    final audioFiles = await _audioFilesDao.getUnassigned();

    return audioFiles.map(_toRecord).toList(growable: false);
  }

  @override
  Future<bool> setTrack({
    required String audioFileId,
    required String? trackId,
    required int updatedAt,
  }) async {
    final updatedRows = await _audioFilesDao.setTrack(
      audioFileId: audioFileId,
      trackId: trackId,
      updatedAt: updatedAt,
    );

    return updatedRows > 0;
  }

  @override
  Future<bool> updateTechnicalProperties({
    required String audioFileId,
    required int? fileSize,
    required int? modifiedAt,
    required String? format,
    required String? codec,
    required int? durationMs,
    required int? bitrate,
    required int? sampleRate,
    required int? channels,
    required int? bitDepth,
    required int updatedAt,
  }) async {
    final updatedRows = await _audioFilesDao.updateTechnicalProperties(
      audioFileId: audioFileId,
      fileSize: fileSize,
      modifiedAt: modifiedAt,
      format: format,
      codec: codec,
      durationMs: durationMs,
      bitrate: bitrate,
      sampleRate: sampleRate,
      channels: channels,
      bitDepth: bitDepth,
      updatedAt: updatedAt,
    );

    return updatedRows > 0;
  }

  @override
  Future<List<AudioFileRecord>> findByFingerprint({
    required String fingerprintValue,
    required String fingerprintAlgorithm,
    required String fingerprintVersion,
  }) async {
    final audioFiles = await _audioFilesDao.findByFingerprint(
      fingerprintValue: fingerprintValue,
      fingerprintAlgorithm: fingerprintAlgorithm,
      fingerprintVersion: fingerprintVersion,
    );

    return audioFiles.map(_toRecord).toList(growable: false);
  }

  @override
  Future<bool> setFingerprint({
    required String audioFileId,
    required String fingerprintValue,
    required String fingerprintAlgorithm,
    required String fingerprintVersion,
    required int fingerprintedAt,
  }) async {
    final updatedRows = await _audioFilesDao.setFingerprint(
      audioFileId: audioFileId,
      fingerprintValue: fingerprintValue,
      fingerprintAlgorithm: fingerprintAlgorithm,
      fingerprintVersion: fingerprintVersion,
      fingerprintedAt: fingerprintedAt,
    );

    return updatedRows > 0;
  }

  @override
  Future<bool> clearFingerprint(String audioFileId) async {
    final updatedRows = await _audioFilesDao.clearFingerprint(audioFileId);

    return updatedRows > 0;
  }

  @override
  Future<bool> deleteAudioFile(String audioFileId) async {
    final deletedRows = await _audioFilesDao.deleteAudioFile(audioFileId);

    return deletedRows > 0;
  }

  AudioFileRecord _toRecord(AudioFile audioFile) {
    return AudioFileRecord(
      audioFileId: audioFile.audioFileId,
      trackId: audioFile.trackId,
      fileSize: audioFile.fileSize,
      modifiedAt: audioFile.modifiedAt,
      format: audioFile.format,
      codec: audioFile.codec,
      durationMs: audioFile.durationMs,
      bitrate: audioFile.bitrate,
      sampleRate: audioFile.sampleRate,
      channels: audioFile.channels,
      bitDepth: audioFile.bitDepth,
      fingerprintValue: audioFile.fingerprintValue,
      fingerprintAlgorithm: audioFile.fingerprintAlgorithm,
      fingerprintVersion: audioFile.fingerprintVersion,
      fingerprintedAt: audioFile.fingerprintedAt,
      createdAt: audioFile.createdAt,
      updatedAt: audioFile.updatedAt,
    );
  }
}
