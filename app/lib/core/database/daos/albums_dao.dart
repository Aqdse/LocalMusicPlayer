import 'package:drift/drift.dart';

import '../database.dart';

class AlbumsDao extends DatabaseAccessor<AppDatabase> {
  AlbumsDao(super.attachedDatabase);

  /// Creates an Album.
  ///
  /// Name normalization is performed by the application layer.
  /// Duplicate normalized titles are allowed.
  Future<int> createAlbum({
    required String albumId,
    required String title,
    required String normalizedTitle,
    int? releaseYear,
    String? releaseDate,
    String? albumType,
    String? edition,
    String? label,
    String? catalogNumber,
    required int createdAt,
    required int updatedAt,
  }) {
    return attachedDatabase
        .into(attachedDatabase.albums)
        .insert(
          AlbumsCompanion.insert(
            albumId: albumId,
            title: title,
            normalizedTitle: normalizedTitle,
            releaseYear: Value(releaseYear),
            releaseDate: Value(releaseDate),
            albumType: Value(albumType),
            edition: Value(edition),
            label: Value(label),
            catalogNumber: Value(catalogNumber),
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
        );
  }

  /// Returns an Album by ID, or null if it does not exist.
  Future<Album?> getById(String albumId) {
    return (attachedDatabase.select(
      attachedDatabase.albums,
    )..where((album) => album.albumId.equals(albumId))).getSingleOrNull();
  }

  /// Returns Albums matching the supplied IDs in deterministic order.
  ///
  /// Returns an empty list without querying the database when [albumIds]
  /// is empty.
  Future<List<Album>> getByIds(List<String> albumIds) {
    if (albumIds.isEmpty) {
      return Future.value([]);
    }

    return (attachedDatabase.select(attachedDatabase.albums)
          ..where((album) => album.albumId.isIn(albumIds))
          ..orderBy([
            (album) => OrderingTerm.asc(album.normalizedTitle),
            (album) => OrderingTerm.asc(album.title),
            (album) => OrderingTerm.asc(album.albumId),
          ]))
        .get();
  }

  /// Returns all Albums with the exact normalized title.
  ///
  /// Multiple Albums may have the same normalized title.
  Future<List<Album>> getByNormalizedTitle(String normalizedTitle) {
    return (attachedDatabase.select(attachedDatabase.albums)
          ..where((album) => album.normalizedTitle.equals(normalizedTitle))
          ..orderBy([
            (album) => OrderingTerm.asc(album.title),
            (album) => OrderingTerm.asc(album.albumId),
          ]))
        .get();
  }

  /// Returns all Albums in deterministic order.
  Future<List<Album>> getAll() {
    return (attachedDatabase.select(attachedDatabase.albums)..orderBy([
          (album) => OrderingTerm.asc(album.normalizedTitle),
          (album) => OrderingTerm.asc(album.title),
          (album) => OrderingTerm.asc(album.albumId),
        ]))
        .get();
  }

  /// Updates an Album's descriptive fields and update timestamp.
  ///
  /// Nullable fields are replaced as supplied, including being set to null.
  /// Returns 0 if the Album does not exist.
  Future<int> updateAlbum({
    required String albumId,
    required String title,
    required String normalizedTitle,
    required int? releaseYear,
    required String? releaseDate,
    required String? albumType,
    required String? edition,
    required String? label,
    required String? catalogNumber,
    required int updatedAt,
  }) {
    return (attachedDatabase.update(
      attachedDatabase.albums,
    )..where((album) => album.albumId.equals(albumId))).write(
      AlbumsCompanion(
        title: Value(title),
        normalizedTitle: Value(normalizedTitle),
        releaseYear: Value(releaseYear),
        releaseDate: Value(releaseDate),
        albumType: Value(albumType),
        edition: Value(edition),
        label: Value(label),
        catalogNumber: Value(catalogNumber),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  /// Deletes an Album.
  ///
  /// SQLite prevents deletion while the Album is referenced by Track Albums.
  /// Album Artist relationships are deleted by the database cascade.
  ///
  /// Returns 0 if the Album does not exist.
  Future<int> deleteAlbum(String albumId) {
    return (attachedDatabase.delete(
      attachedDatabase.albums,
    )..where((album) => album.albumId.equals(albumId))).go();
  }

  /// Adds an Artist relationship to an Album.
  ///
  /// The same Artist may have multiple roles on one Album.
  /// Duplicate (Album, Artist, Role) relationships are rejected by SQLite.
  Future<int> addAlbumArtist({
    required String albumId,
    required String artistId,
    required String role,
    int position = 0,
  }) {
    return attachedDatabase
        .into(attachedDatabase.albumArtists)
        .insert(
          AlbumArtistsCompanion.insert(
            albumId: albumId,
            artistId: artistId,
            role: role,
            position: Value(position),
          ),
        );
  }

  /// Returns the Artist relationships for an Album.
  ///
  /// Results are ordered by position, Artist ID and role.
  Future<List<AlbumArtist>> getArtistsForAlbum(String albumId) {
    return (attachedDatabase.select(attachedDatabase.albumArtists)
          ..where((link) => link.albumId.equals(albumId))
          ..orderBy([
            (link) => OrderingTerm.asc(link.position),
            (link) => OrderingTerm.asc(link.artistId),
            (link) => OrderingTerm.asc(link.role),
          ]))
        .get();
  }

  /// Updates the position of an Artist relationship within an Album.
  ///
  /// Returns 0 if the relationship does not exist.
  Future<int> updateAlbumArtistPosition({
    required String albumId,
    required String artistId,
    required String role,
    required int position,
  }) {
    return (attachedDatabase.update(attachedDatabase.albumArtists)..where(
          (link) =>
              link.albumId.equals(albumId) &
              link.artistId.equals(artistId) &
              link.role.equals(role),
        ))
        .write(AlbumArtistsCompanion(position: Value(position)));
  }

  /// Removes an Artist relationship from an Album.
  ///
  /// Returns 0 if the relationship does not exist.
  Future<int> removeAlbumArtist({
    required String albumId,
    required String artistId,
    required String role,
  }) {
    return (attachedDatabase.delete(attachedDatabase.albumArtists)..where(
          (link) =>
              link.albumId.equals(albumId) &
              link.artistId.equals(artistId) &
              link.role.equals(role),
        ))
        .go();
  }

  /// Returns the total number of Albums.
  Future<int> countAll() async {
    final result = await attachedDatabase
        .customSelect(
          'SELECT COUNT(*) AS album_count FROM albums',
          readsFrom: {attachedDatabase.albums},
        )
        .getSingle();

    return result.read<int>('album_count');
  }
}
