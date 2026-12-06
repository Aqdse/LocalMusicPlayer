import '../contracts/album_repository.dart';
import '../daos/albums_dao.dart';
import '../database.dart';
import '../models/album_artist_record.dart';
import '../models/album_record.dart';

class DriftAlbumRepository implements AlbumRepository {
  DriftAlbumRepository(this._albumsDao);

  final AlbumsDao _albumsDao;

  @override
  Future<void> createAlbum({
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
  }) async {
    await _albumsDao.createAlbum(
      albumId: albumId,
      title: title,
      normalizedTitle: normalizedTitle,
      releaseYear: releaseYear,
      releaseDate: releaseDate,
      albumType: albumType,
      edition: edition,
      label: label,
      catalogNumber: catalogNumber,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  Future<AlbumRecord?> getById(String albumId) async {
    final album = await _albumsDao.getById(albumId);
    return album == null ? null : _toAlbumRecord(album);
  }

  @override
  Future<List<AlbumRecord>> getByIds(List<String> albumIds) async {
    final albums = await _albumsDao.getByIds(albumIds);
    return albums.map(_toAlbumRecord).toList(growable: false);
  }

  @override
  Future<List<AlbumRecord>> getByNormalizedTitle(String normalizedTitle) async {
    final albums = await _albumsDao.getByNormalizedTitle(normalizedTitle);
    return albums.map(_toAlbumRecord).toList(growable: false);
  }

  @override
  Future<List<AlbumRecord>> getAll() async {
    final albums = await _albumsDao.getAll();
    return albums.map(_toAlbumRecord).toList(growable: false);
  }

  @override
  Future<bool> updateAlbum({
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
  }) async {
    final updatedRows = await _albumsDao.updateAlbum(
      albumId: albumId,
      title: title,
      normalizedTitle: normalizedTitle,
      releaseYear: releaseYear,
      releaseDate: releaseDate,
      albumType: albumType,
      edition: edition,
      label: label,
      catalogNumber: catalogNumber,
      updatedAt: updatedAt,
    );

    return updatedRows > 0;
  }

  @override
  Future<bool> deleteAlbum(String albumId) async {
    final deletedRows = await _albumsDao.deleteAlbum(albumId);
    return deletedRows > 0;
  }

  @override
  Future<void> addAlbumArtist({
    required String albumId,
    required String artistId,
    required String role,
    int position = 0,
  }) async {
    await _albumsDao.addAlbumArtist(
      albumId: albumId,
      artistId: artistId,
      role: role,
      position: position,
    );
  }

  @override
  Future<List<AlbumArtistRecord>> getArtistsForAlbum(String albumId) async {
    final links = await _albumsDao.getArtistsForAlbum(albumId);

    return links
        .map(
          (link) => AlbumArtistRecord(
            albumId: link.albumId,
            artistId: link.artistId,
            role: link.role,
            position: link.position,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<bool> updateAlbumArtistPosition({
    required String albumId,
    required String artistId,
    required String role,
    required int position,
  }) async {
    final updatedRows = await _albumsDao.updateAlbumArtistPosition(
      albumId: albumId,
      artistId: artistId,
      role: role,
      position: position,
    );

    return updatedRows > 0;
  }

  @override
  Future<bool> removeAlbumArtist({
    required String albumId,
    required String artistId,
    required String role,
  }) async {
    final deletedRows = await _albumsDao.removeAlbumArtist(
      albumId: albumId,
      artistId: artistId,
      role: role,
    );

    return deletedRows > 0;
  }

  @override
  Future<int> countAll() => _albumsDao.countAll();

  AlbumRecord _toAlbumRecord(Album album) {
    return AlbumRecord(
      albumId: album.albumId,
      title: album.title,
      normalizedTitle: album.normalizedTitle,
      releaseYear: album.releaseYear,
      releaseDate: album.releaseDate,
      albumType: album.albumType,
      edition: album.edition,
      label: album.label,
      catalogNumber: album.catalogNumber,
      createdAt: album.createdAt,
      updatedAt: album.updatedAt,
    );
  }
}
