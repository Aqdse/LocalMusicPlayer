import 'package:drift/drift.dart';

import '../database.dart';

class TrackRedirectsDao extends DatabaseAccessor<AppDatabase> {
  TrackRedirectsDao(super.attachedDatabase);

  /// Creates a persistent redirect from an old Track ID to a canonical Track.
  ///
  /// The database enforces Track existence, uniqueness of the old Track ID,
  /// and the prohibition against redirecting a Track to itself.
  ///
  /// Cycle detection and Track status changes belong to Media Library.
  Future<int> createRedirect({
    required String oldTrackId,
    required String canonicalTrackId,
    required int mergedAt,
    String? reason,
  }) {
    return attachedDatabase
        .into(attachedDatabase.trackRedirects)
        .insert(
          TrackRedirectsCompanion.insert(
            oldTrackId: oldTrackId,
            canonicalTrackId: canonicalTrackId,
            mergedAt: mergedAt,
            reason: Value(reason),
          ),
        );
  }

  /// Returns the redirect for an old Track ID, or null if none exists.
  Future<TrackRedirect?> getByOldTrackId(String oldTrackId) {
    return (attachedDatabase.select(attachedDatabase.trackRedirects)
          ..where((redirect) => redirect.oldTrackId.equals(oldTrackId)))
        .getSingleOrNull();
  }

  /// Returns all redirects pointing to the supplied canonical Track ID.
  ///
  /// Results are ordered by merge time, then by old Track ID.
  Future<List<TrackRedirect>> getByCanonicalTrackId(String canonicalTrackId) {
    return (attachedDatabase.select(attachedDatabase.trackRedirects)
          ..where(
            (redirect) => redirect.canonicalTrackId.equals(canonicalTrackId),
          )
          ..orderBy([
            (redirect) => OrderingTerm.asc(redirect.mergedAt),
            (redirect) => OrderingTerm.asc(redirect.oldTrackId),
          ]))
        .get();
  }

  /// Returns all redirects in deterministic merge-time and ID order.
  Future<List<TrackRedirect>> getAll() {
    return (attachedDatabase.select(attachedDatabase.trackRedirects)..orderBy([
          (redirect) => OrderingTerm.asc(redirect.mergedAt),
          (redirect) => OrderingTerm.asc(redirect.oldTrackId),
        ]))
        .get();
  }

  /// Returns the total number of stored redirects.
  Future<int> countAll() async {
    final result = await attachedDatabase
        .customSelect(
          'SELECT COUNT(*) AS redirect_count FROM track_redirects',
          readsFrom: {attachedDatabase.trackRedirects},
        )
        .getSingle();

    return result.read<int>('redirect_count');
  }
}
