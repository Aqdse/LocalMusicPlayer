import 'package:drift/drift.dart';

import '../database.dart';
import '../models/track_query.dart';

class TracksPageData {
  const TracksPageData({required this.tracks, required this.totalCount});

  final List<Track> tracks;
  final int totalCount;
}

class TracksDao extends DatabaseAccessor<AppDatabase> {
  TracksDao(super.attachedDatabase);

  Future<int> createTrack({required String trackId, required int createdAt}) {
    return attachedDatabase
        .into(attachedDatabase.tracks)
        .insert(
          TracksCompanion.insert(
            trackId: trackId,
            createdAt: createdAt,
            updatedAt: createdAt,
          ),
        );
  }

  Future<Track?> getById(String trackId) {
    return (attachedDatabase.select(
      attachedDatabase.tracks,
    )..where((track) => track.trackId.equals(trackId))).getSingleOrNull();
  }

  Future<List<Track>> getByIds(List<String> trackIds) {
    if (trackIds.isEmpty) {
      return Future.value([]);
    }

    return (attachedDatabase.select(attachedDatabase.tracks)
          ..where((track) => track.trackId.isIn(trackIds))
          ..orderBy([
            (track) => OrderingTerm.asc(track.createdAt),
            (track) => OrderingTerm.asc(track.trackId),
          ]))
        .get();
  }

  Future<List<Track>> getByStatus(String status) {
    _validateStatus(status);

    return (attachedDatabase.select(attachedDatabase.tracks)
          ..where((track) => track.recordStatus.equals(status))
          ..orderBy([
            (track) => OrderingTerm.asc(track.createdAt),
            (track) => OrderingTerm.asc(track.trackId),
          ]))
        .get();
  }

  /// Returns the Artist relationships for a Track.
  ///
  /// Results are ordered by position, Artist ID and role.
  Future<List<TrackArtist>> getArtistsForTrack(String trackId) {
    return (attachedDatabase.select(attachedDatabase.trackArtists)
          ..where((link) => link.trackId.equals(trackId))
          ..orderBy([
            (link) => OrderingTerm.asc(link.position),
            (link) => OrderingTerm.asc(link.artistId),
            (link) => OrderingTerm.asc(link.role),
          ]))
        .get();
  }

  /// Returns the Album occurrences for a Track.
  ///
  /// Multiple occurrences of the same Track in different Albums are retained.
  /// Results are ordered by disc number, track number and occurrence ID.
  Future<List<TrackAlbum>> getAlbumsForTrack(String trackId) {
    return (attachedDatabase.select(attachedDatabase.trackAlbums)
          ..where((link) => link.trackId.equals(trackId))
          ..orderBy([
            (link) => OrderingTerm.asc(link.discNumber),
            (link) => OrderingTerm.asc(link.trackNumber),
            (link) => OrderingTerm.asc(link.trackAlbumId),
          ]))
        .get();
  }

  /// Returns a filtered and sorted page of Tracks.
  ///
  /// Filtering, sorting, pagination and counting are performed in SQLite.
  /// The operation does not load the complete library into memory.
  Future<TracksPageData> getPage(TrackQuery query) async {
    if (query.pageSize <= 0) {
      throw ArgumentError.value(
        query.pageSize,
        'pageSize',
        'Page size must be greater than zero.',
      );
    }

    if (query.offset < 0) {
      throw ArgumentError.value(
        query.offset,
        'offset',
        'Offset cannot be negative.',
      );
    }

    final where = _buildWhereClause(query);

    return attachedDatabase.transaction(() async {
      final countRow = await attachedDatabase
          .customSelect(
            'SELECT COUNT(*) AS total_count '
            'FROM tracks AS t '
            'WHERE ${where.sql}',
            variables: where.variables,
            readsFrom: {
              attachedDatabase.tracks,
              attachedDatabase.trackMetadata,
              attachedDatabase.trackArtists,
              attachedDatabase.artists,
              attachedDatabase.trackAlbums,
              attachedDatabase.albums,
              attachedDatabase.trackTags,
              attachedDatabase.audioFiles,
              attachedDatabase.sourceAudioFiles,
              attachedDatabase.musicSources,
            },
          )
          .getSingle();

      final totalCount = countRow.read<int>('total_count');

      final sortExpression = _sortExpression(query.sortField);
      final direction = query.descending ? 'DESC' : 'ASC';

      final pageVariables = <Variable<Object>>[
        ...where.variables,
        Variable<int>(query.pageSize),
        Variable<int>(query.offset),
      ];

      final rows = await attachedDatabase
          .customSelect(
            '''
            SELECT
              t.track_id,
              t.created_at,
              t.updated_at,
              t.record_status
            FROM tracks AS t
            WHERE ${where.sql}
            ORDER BY $sortExpression $direction, t.track_id ASC
            LIMIT ? OFFSET ?
            ''',
            variables: pageVariables,
            readsFrom: {
              attachedDatabase.tracks,
              attachedDatabase.trackMetadata,
              attachedDatabase.trackArtists,
              attachedDatabase.artists,
              attachedDatabase.trackAlbums,
              attachedDatabase.albums,
              attachedDatabase.trackTags,
              attachedDatabase.audioFiles,
              attachedDatabase.sourceAudioFiles,
              attachedDatabase.musicSources,
            },
          )
          .get();

      final tracks = rows
          .map(
            (row) => Track(
              trackId: row.read<String>('track_id'),
              createdAt: row.read<int>('created_at'),
              updatedAt: row.read<int>('updated_at'),
              recordStatus: row.read<String>('record_status'),
            ),
          )
          .toList(growable: false);

      return TracksPageData(tracks: tracks, totalCount: totalCount);
    });
  }

  Future<int> updateRecordStatus({
    required String trackId,
    required String status,
    required int updatedAt,
  }) {
    if (status != 'active' && status != 'archived') {
      throw ArgumentError.value(
        status,
        'status',
        'Expected active or archived. '
            'The merged status requires a dedicated merge operation.',
      );
    }

    return (attachedDatabase.update(
      attachedDatabase.tracks,
    )..where((track) => track.trackId.equals(trackId))).write(
      TracksCompanion(recordStatus: Value(status), updatedAt: Value(updatedAt)),
    );
  }

  Future<int> countAll() async {
    final result = await attachedDatabase
        .customSelect(
          'SELECT COUNT(*) AS track_count FROM tracks',
          readsFrom: {attachedDatabase.tracks},
        )
        .getSingle();

    return result.read<int>('track_count');
  }

  Future<int> countByStatus(String status) async {
    _validateStatus(status);

    final result = await attachedDatabase
        .customSelect(
          'SELECT COUNT(*) AS track_count '
          'FROM tracks '
          'WHERE record_status = ?',
          variables: [Variable<String>(status)],
          readsFrom: {attachedDatabase.tracks},
        )
        .getSingle();

    return result.read<int>('track_count');
  }

  _TrackWhereClause _buildWhereClause(TrackQuery query) {
    final conditions = <String>[];
    final variables = <Variable<Object>>[];

    if (query.status != null) {
      conditions.add('t.record_status = ?');
      variables.add(Variable<String>(query.status!.name));
    }

    if (query.artistId != null) {
      conditions.add('''
        EXISTS (
          SELECT 1
          FROM track_artists AS ta
          WHERE ta.track_id = t.track_id
            AND ta.artist_id = ?
        )
      ''');
      variables.add(Variable<String>(query.artistId!));
    }

    if (query.albumId != null) {
      conditions.add('''
        EXISTS (
          SELECT 1
          FROM track_albums AS ta
          WHERE ta.track_id = t.track_id
            AND ta.album_id = ?
        )
      ''');
      variables.add(Variable<String>(query.albumId!));
    }

    if (query.tagId != null) {
      conditions.add('''
        EXISTS (
          SELECT 1
          FROM track_tags AS tt
          WHERE tt.track_id = t.track_id
            AND tt.tag_id = ?
        )
      ''');
      variables.add(Variable<String>(query.tagId!));
    }

    if (query.sourceId != null) {
      conditions.add('''
        EXISTS (
          SELECT 1
          FROM audio_files AS af
          INNER JOIN source_audio_files AS saf
            ON saf.audio_file_id = af.audio_file_id
          INNER JOIN music_sources AS ms
            ON ms.source_id = saf.source_id
          WHERE af.track_id = t.track_id
            AND saf.source_id = ?
            AND ms.deleted_at IS NULL
        )
      ''');
      variables.add(Variable<String>(query.sourceId!));
    }

    final searchText = query.searchText?.trim();

    if (searchText != null && searchText.isNotEmpty) {
      final escaped = _escapeLikePattern(searchText);
      final pattern = '%$escaped%';

      conditions.add('''
        (
          EXISTS (
            SELECT 1
            FROM track_metadata AS tm
            WHERE tm.track_id = t.track_id
              AND tm.title LIKE ? ESCAPE '!'
          )
          OR EXISTS (
            SELECT 1
            FROM track_artists AS ta
            INNER JOIN artists AS a
              ON a.artist_id = ta.artist_id
            WHERE ta.track_id = t.track_id
              AND a.name LIKE ? ESCAPE '!'
          )
          OR EXISTS (
            SELECT 1
            FROM track_albums AS tal
            INNER JOIN albums AS al
              ON al.album_id = tal.album_id
            WHERE tal.track_id = t.track_id
              AND al.title LIKE ? ESCAPE '!'
          )
        )
      ''');

      variables.add(Variable<String>(pattern));
      variables.add(Variable<String>(pattern));
      variables.add(Variable<String>(pattern));
    }

    if (conditions.isEmpty) {
      return _TrackWhereClause(sql: '1 = 1', variables: variables);
    }

    return _TrackWhereClause(
      sql: conditions.join(' AND '),
      variables: variables,
    );
  }

  String _sortExpression(TrackSortField sortField) {
    return switch (sortField) {
      TrackSortField.title =>
        '''
        COALESCE(
          (
            SELECT tm.title
            FROM track_metadata AS tm
            WHERE tm.track_id = t.track_id
          ),
          ''
        ) COLLATE NOCASE
      ''',
      TrackSortField.year =>
        '''
        COALESCE(
          (
            SELECT tm.year
            FROM track_metadata AS tm
            WHERE tm.track_id = t.track_id
          ),
          0
        )
      ''',
      TrackSortField.createdAt => 't.created_at',
      TrackSortField.updatedAt => 't.updated_at',
    };
  }

  String _escapeLikePattern(String value) {
    return value
        .replaceAll('!', '!!')
        .replaceAll('%', '!%')
        .replaceAll('_', '!_');
  }

  void _validateStatus(String status) {
    const allowedStatuses = {'active', 'merged', 'archived'};

    if (!allowedStatuses.contains(status)) {
      throw ArgumentError.value(
        status,
        'status',
        'Expected active, merged or archived.',
      );
    }
  }
}

class _TrackWhereClause {
  const _TrackWhereClause({required this.sql, required this.variables});

  final String sql;
  final List<Variable<Object>> variables;
}
