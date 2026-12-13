import '../contracts/v6_audio_file_repository.dart';
import '../models/v6_audio_file_record.dart';
import 'v6_audio_files_dao.dart';

/// Schema v6 AudioFile repository, kept separate from the v5 runtime.
class DriftV6AudioFileRepository implements V6AudioFileRepository {
  DriftV6AudioFileRepository(this._dao);

  final V6AudioFilesDao _dao;

  @override
  Future<void> createAudioFile({
    required String audioFileId,
    required int createdAt,
    required int updatedAt,
    int? fileSize,
    int? modifiedAt,
    String? format,
    String? codec,
    int? durationMs,
    int? bitrate,
    int? sampleRate,
    int? totalSamples,
    int? channels,
    int? bitDepth,
  }) async {
    await _dao.createAudioFile(
      audioFileId: audioFileId,
      createdAt: createdAt,
      updatedAt: updatedAt,
      fileSize: fileSize,
      modifiedAt: modifiedAt,
      format: format,
      codec: codec,
      durationMs: durationMs,
      bitrate: bitrate,
      sampleRate: sampleRate,
      totalSamples: totalSamples,
      channels: channels,
      bitDepth: bitDepth,
    );
  }

  @override
  Future<V6AudioFileRecord?> getById(String audioFileId) async {
    final row = await _dao.getById(audioFileId);
    return row == null ? null : _toRecord(row);
  }

  @override
  Future<List<V6AudioFileRecord>> getAll() async {
    final rows = await _dao.getAll();
    return rows
        .map<V6AudioFileRecord>((row) => _toRecord(row))
        .toList(growable: false);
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
    required int? totalSamples,
    required int? channels,
    required int? bitDepth,
    required int updatedAt,
  }) async {
    return await _dao.updateTechnicalProperties(
          audioFileId: audioFileId,
          fileSize: fileSize,
          modifiedAt: modifiedAt,
          format: format,
          codec: codec,
          durationMs: durationMs,
          bitrate: bitrate,
          sampleRate: sampleRate,
          totalSamples: totalSamples,
          channels: channels,
          bitDepth: bitDepth,
          updatedAt: updatedAt,
        ) >
        0;
  }

  @override
  Future<List<V6AudioFileRecord>> findByFingerprint({
    required String fingerprintValue,
    required String fingerprintAlgorithm,
    required String fingerprintVersion,
  }) async {
    final rows = await _dao.findByFingerprint(
      fingerprintValue: fingerprintValue,
      fingerprintAlgorithm: fingerprintAlgorithm,
      fingerprintVersion: fingerprintVersion,
    );
    return rows.map(_toRecord).toList(growable: false);
  }

  @override
  Future<bool> setFingerprint({
    required String audioFileId,
    required String fingerprintValue,
    required String fingerprintAlgorithm,
    required String fingerprintVersion,
    required int fingerprintedAt,
  }) async {
    return await _dao.setFingerprint(
          audioFileId: audioFileId,
          fingerprintValue: fingerprintValue,
          fingerprintAlgorithm: fingerprintAlgorithm,
          fingerprintVersion: fingerprintVersion,
          fingerprintedAt: fingerprintedAt,
        ) >
        0;
  }

  @override
  Future<bool> clearFingerprint(String audioFileId) async {
    return await _dao.clearFingerprint(audioFileId) > 0;
  }

  @override
  Future<bool> deleteAudioFile(String audioFileId) async {
    return await _dao.deleteAudioFile(audioFileId) > 0;
  }

  V6AudioFileRecord _toRecord(V6AudioFileRow row) {
    return V6AudioFileRecord(
      audioFileId: row.audioFileId,
      fileSize: row.fileSize,
      modifiedAt: row.modifiedAt,
      format: row.format,
      codec: row.codec,
      durationMs: row.durationMs,
      bitrate: row.bitrate,
      sampleRate: row.sampleRate,
      totalSamples: row.totalSamples,
      channels: row.channels,
      bitDepth: row.bitDepth,
      fingerprintValue: row.fingerprintValue,
      fingerprintAlgorithm: row.fingerprintAlgorithm,
      fingerprintVersion: row.fingerprintVersion,
      fingerprintedAt: row.fingerprintedAt,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
