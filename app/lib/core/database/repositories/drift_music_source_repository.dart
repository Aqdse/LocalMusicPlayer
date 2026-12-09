// ignore: experimental_member_use
import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:sqlite3/sqlite3.dart' show SqliteException, SqlExtendedError;

import '../contracts/music_source_repository.dart';
import '../daos/music_sources_dao.dart';
import '../database.dart';
import '../models/music_source_record.dart';

class DriftMusicSourceRepository implements MusicSourceRepository {
  DriftMusicSourceRepository(this._musicSourcesDao);

  final MusicSourcesDao _musicSourcesDao;

  @override
  Future<void> addSource({
    required String sourceId,
    required String sourceUri,
    required String normalizedSourceUri,
    required String displayName,
    required MusicSourceType sourceType,
    required MusicSourceAccessStatus accessStatus,
    required int addedAt,
    bool isEnabled = true,
    String? platformAccessDataJson,
  }) async {
    try {
      await _musicSourcesDao.addSource(
        sourceId: sourceId,
        sourceUri: sourceUri,
        normalizedSourceUri: normalizedSourceUri,
        displayName: displayName,
        sourceType: _sourceTypeToString(sourceType),
        accessStatus: _accessStatusToString(accessStatus),
        addedAt: addedAt,
        isEnabled: isEnabled,
        platformAccessDataJson: platformAccessDataJson,
      );
    } catch (error) {
      if (_isActiveSourceUriConflict(error)) {
        throw MusicSourceUriConflictException(normalizedSourceUri);
      }
      rethrow;
    }
  }

  @override
  Future<MusicSourceRecord?> getById(String sourceId) async {
    final source = await _musicSourcesDao.getById(sourceId);
    return source == null ? null : _toRecord(source);
  }

  @override
  Future<List<MusicSourceRecord>> getActiveSources() async {
    final sources = await _musicSourcesDao.getActiveSources();

    return sources.map(_toRecord).toList(growable: false);
  }

  @override
  Future<bool> updateSourceLocationAndAccessData({
    required String sourceId,
    required String sourceUri,
    required String normalizedSourceUri,
    required String displayName,
    required MusicSourceAccessStatus accessStatus,
    required String? platformAccessDataJson,
  }) async {
    try {
      final updatedRows = await _musicSourcesDao
          .updateSourceLocationAndAccessData(
            sourceId: sourceId,
            sourceUri: sourceUri,
            normalizedSourceUri: normalizedSourceUri,
            displayName: displayName,
            accessStatus: _accessStatusToString(accessStatus),
            platformAccessDataJson: platformAccessDataJson,
          );

      return updatedRows > 0;
    } catch (error) {
      if (_isActiveSourceUriConflict(error)) {
        throw MusicSourceUriConflictException(normalizedSourceUri);
      }
      rethrow;
    }
  }

  @override
  Future<bool> updateAccessStatus({
    required String sourceId,
    required MusicSourceAccessStatus accessStatus,
  }) async {
    final updatedRows = await _musicSourcesDao.updateAccessStatus(
      sourceId: sourceId,
      accessStatus: _accessStatusToString(accessStatus),
    );

    return updatedRows > 0;
  }

  @override
  Future<bool> setEnabled({
    required String sourceId,
    required bool enabled,
  }) async {
    final updatedRows = await _musicSourcesDao.setEnabled(
      sourceId: sourceId,
      enabled: enabled,
    );

    return updatedRows > 0;
  }

  @override
  Future<bool> softDelete({
    required String sourceId,
    required int deletedAt,
  }) async {
    final deletedRows = await _musicSourcesDao.softDelete(
      sourceId: sourceId,
      deletedAt: deletedAt,
    );

    return deletedRows > 0;
  }

  bool _isActiveSourceUriConflict(Object error) {
    final cause = _unwrapRemoteException(error);

    return cause is SqliteException &&
        cause.extendedResultCode == SqlExtendedError.SQLITE_CONSTRAINT_UNIQUE &&
        cause.message ==
            'UNIQUE constraint failed: music_sources.normalized_source_uri';
  }

  Object _unwrapRemoteException(Object error) {
    if (error is DriftRemoteException) {
      return _unwrapRemoteException(error.remoteCause);
    }

    return error;
  }

  MusicSourceRecord _toRecord(MusicSource source) {
    return MusicSourceRecord(
      sourceId: source.sourceId,
      sourceUri: source.sourceUri,
      normalizedSourceUri: source.normalizedSourceUri,
      displayName: source.displayName,
      sourceType: _sourceTypeFromString(source.sourceType),
      accessStatus: _accessStatusFromString(source.accessStatus),
      isEnabled: source.isEnabled == 1,
      platformAccessDataJson: source.platformAccessDataJson,
      addedAt: source.addedAt,
      deletedAt: source.deletedAt,
    );
  }

  String _sourceTypeToString(MusicSourceType type) {
    return switch (type) {
      MusicSourceType.folder => 'folder',
      MusicSourceType.singleFile => 'single_file',
    };
  }

  MusicSourceType _sourceTypeFromString(String type) {
    return switch (type) {
      'folder' => MusicSourceType.folder,
      'single_file' => MusicSourceType.singleFile,
      _ => throw StateError('Unknown Music Source type: $type'),
    };
  }

  String _accessStatusToString(MusicSourceAccessStatus status) {
    return switch (status) {
      MusicSourceAccessStatus.available => 'available',
      MusicSourceAccessStatus.unavailable => 'unavailable',
      MusicSourceAccessStatus.permissionDenied => 'permission_denied',
    };
  }

  MusicSourceAccessStatus _accessStatusFromString(String status) {
    return switch (status) {
      'available' => MusicSourceAccessStatus.available,
      'unavailable' => MusicSourceAccessStatus.unavailable,
      'permission_denied' => MusicSourceAccessStatus.permissionDenied,
      _ => throw StateError('Unknown Music Source access status: $status'),
    };
  }
}
