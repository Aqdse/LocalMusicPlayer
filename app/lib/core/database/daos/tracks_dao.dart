import 'package:drift/drift.dart';

import '../database.dart';

class TracksDao extends DatabaseAccessor<AppDatabase> {
  TracksDao(super.attachedDatabase);

  /// Creates a new Track record.
  ///
  /// This operation only writes to the database.
  /// It does not create, modify or move any audio file.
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

  /// Returns a Track by its ID, or null if it does not exist.
  Future<Track?> getById(String trackId) {
    return (attachedDatabase.select(
      attachedDatabase.tracks,
    )..where((track) => track.trackId.equals(trackId))).getSingleOrNull();
  }

  /// Returns Tracks matching the supplied IDs.
  ///
  /// An empty ID list returns an empty result.
  /// Results are ordered by creation time, then by Track ID.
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

  /// Returns Tracks with the requested record status.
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

  /// Updates a Track's status and update timestamp.
  ///
  /// The 'merged' status is intentionally excluded.
  /// Track merging must be performed as a separate transactional
  /// operation that also moves related records and creates a redirect.
  ///
  /// Returns the number of updated rows (0 if the Track does not exist).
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

  /// Returns the total number of Track records.
  Future<int> countAll() async {
    final result = await attachedDatabase
        .customSelect(
          'SELECT COUNT(*) AS track_count FROM tracks',
          readsFrom: {attachedDatabase.tracks},
        )
        .getSingle();

    return result.read<int>('track_count');
  }

  /// Returns the number of Tracks with the requested status.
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
