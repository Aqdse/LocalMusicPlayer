import '../contracts/track_repository.dart';
import '../daos/tracks_dao.dart';
import '../database.dart';
import '../models/track_album_record.dart';
import '../models/track_artist_record.dart';
import '../models/track_page_record.dart';
import '../models/track_query.dart';
import '../models/track_record.dart';

class DriftTrackRepository implements TrackRepository {
  DriftTrackRepository(this._tracksDao);

  final TracksDao _tracksDao;

  @override
  Future<void> createTrack({
    required String trackId,
    required int createdAt,
  }) async {
    await _tracksDao.createTrack(trackId: trackId, createdAt: createdAt);
  }

  @override
  Future<TrackRecord?> getById(String trackId) async {
    final track = await _tracksDao.getById(trackId);
    return track == null ? null : _toRecord(track);
  }

  @override
  Future<List<TrackRecord>> getByIds(List<String> trackIds) async {
    final tracks = await _tracksDao.getByIds(trackIds);
    return tracks.map(_toRecord).toList(growable: false);
  }

  @override
  Future<List<TrackRecord>> getByStatus(TrackRecordStatus status) async {
    final tracks = await _tracksDao.getByStatus(_statusToString(status));

    return tracks.map(_toRecord).toList(growable: false);
  }

  @override
  Future<TrackPageRecord> getPage(TrackQuery query) async {
    final page = await _tracksDao.getPage(query);

    return TrackPageRecord(
      tracks: page.tracks.map(_toRecord).toList(growable: false),
      totalCount: page.totalCount,
    );
  }

  @override
  Future<List<TrackArtistRecord>> getArtistsForTrack(String trackId) async {
    final links = await _tracksDao.getArtistsForTrack(trackId);

    return links
        .map(
          (link) => TrackArtistRecord(
            trackId: link.trackId,
            artistId: link.artistId,
            role: link.role,
            position: link.position,
            origin: link.origin,
            sourceAudioFileId: link.sourceAudioFileId,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<TrackAlbumRecord>> getAlbumsForTrack(String trackId) async {
    final links = await _tracksDao.getAlbumsForTrack(trackId);

    return links
        .map(
          (link) => TrackAlbumRecord(
            trackAlbumId: link.trackAlbumId,
            trackId: link.trackId,
            albumId: link.albumId,
            discNumber: link.discNumber,
            trackNumber: link.trackNumber,
            origin: link.origin,
            sourceAudioFileId: link.sourceAudioFileId,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<bool> updateStatus({
    required String trackId,
    required TrackRecordStatus status,
    required int updatedAt,
  }) async {
    if (status == TrackRecordStatus.merged) {
      throw ArgumentError.value(
        status,
        'status',
        'Merged status requires a dedicated Track merge operation.',
      );
    }

    final updatedRows = await _tracksDao.updateRecordStatus(
      trackId: trackId,
      status: _statusToString(status),
      updatedAt: updatedAt,
    );

    return updatedRows > 0;
  }

  @override
  Future<int> countAll() => _tracksDao.countAll();

  @override
  Future<int> countByStatus(TrackRecordStatus status) {
    return _tracksDao.countByStatus(_statusToString(status));
  }

  TrackRecord _toRecord(Track track) {
    return TrackRecord(
      trackId: track.trackId,
      createdAt: track.createdAt,
      updatedAt: track.updatedAt,
      status: _statusFromString(track.recordStatus),
    );
  }

  String _statusToString(TrackRecordStatus status) {
    return switch (status) {
      TrackRecordStatus.active => 'active',
      TrackRecordStatus.merged => 'merged',
      TrackRecordStatus.archived => 'archived',
    };
  }

  TrackRecordStatus _statusFromString(String status) {
    return switch (status) {
      'active' => TrackRecordStatus.active,
      'merged' => TrackRecordStatus.merged,
      'archived' => TrackRecordStatus.archived,
      _ => throw StateError('Unknown Track status: $status'),
    };
  }
}
