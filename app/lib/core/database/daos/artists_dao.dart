import 'package:drift/drift.dart';

import '../database.dart';

class ArtistsDao extends DatabaseAccessor<AppDatabase> {
  ArtistsDao(super.attachedDatabase);

  /// Creates a new Artist.
  ///
  /// Name normalization is performed by the application layer.
  /// Duplicate normalized names are allowed.
  Future<int> createArtist({
    required String artistId,
    required String name,
    required String normalizedName,
    required int createdAt,
    required int updatedAt,
  }) {
    return attachedDatabase
        .into(attachedDatabase.artists)
        .insert(
          ArtistsCompanion.insert(
            artistId: artistId,
            name: name,
            normalizedName: normalizedName,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
        );
  }

  /// Returns an Artist by ID, or null if it does not exist.
  Future<Artist?> getById(String artistId) {
    return (attachedDatabase.select(
      attachedDatabase.artists,
    )..where((artist) => artist.artistId.equals(artistId))).getSingleOrNull();
  }

  /// Returns Artists matching the supplied IDs.
  ///
  /// An empty ID list returns an empty result.
  /// Results are ordered by creation time, then by Artist ID.
  Future<List<Artist>> getByIds(List<String> artistIds) {
    if (artistIds.isEmpty) {
      return Future.value([]);
    }

    return (attachedDatabase.select(attachedDatabase.artists)
          ..where((artist) => artist.artistId.isIn(artistIds))
          ..orderBy([
            (artist) => OrderingTerm.asc(artist.createdAt),
            (artist) => OrderingTerm.asc(artist.artistId),
          ]))
        .get();
  }

  /// Returns all Artists with the exact normalized name.
  ///
  /// Multiple Artists may have the same normalized name.
  Future<List<Artist>> getByNormalizedName(String normalizedName) {
    return (attachedDatabase.select(attachedDatabase.artists)
          ..where((artist) => artist.normalizedName.equals(normalizedName))
          ..orderBy([
            (artist) => OrderingTerm.asc(artist.createdAt),
            (artist) => OrderingTerm.asc(artist.artistId),
          ]))
        .get();
  }

  /// Returns all Artists ordered by normalized name, name and ID.
  Future<List<Artist>> getAll() {
    return (attachedDatabase.select(attachedDatabase.artists)..orderBy([
          (artist) => OrderingTerm.asc(artist.normalizedName),
          (artist) => OrderingTerm.asc(artist.name),
          (artist) => OrderingTerm.asc(artist.artistId),
        ]))
        .get();
  }

  /// Updates an Artist's name, normalized name and update timestamp.
  ///
  /// Returns 0 if the Artist does not exist.
  Future<int> updateArtist({
    required String artistId,
    required String name,
    required String normalizedName,
    required int updatedAt,
  }) {
    return (attachedDatabase.update(
      attachedDatabase.artists,
    )..where((artist) => artist.artistId.equals(artistId))).write(
      ArtistsCompanion(
        name: Value(name),
        normalizedName: Value(normalizedName),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  /// Deletes an Artist.
  ///
  /// SQLite foreign keys prevent deletion while the Artist is referenced
  /// by Track or Album relationships.
  ///
  /// Returns 0 if the Artist does not exist.
  Future<int> deleteArtist(String artistId) {
    return (attachedDatabase.delete(
      attachedDatabase.artists,
    )..where((artist) => artist.artistId.equals(artistId))).go();
  }

  /// Returns the total number of Artists.
  Future<int> countAll() async {
    final result = await attachedDatabase
        .customSelect(
          'SELECT COUNT(*) AS artist_count FROM artists',
          readsFrom: {attachedDatabase.artists},
        )
        .getSingle();

    return result.read<int>('artist_count');
  }
}
