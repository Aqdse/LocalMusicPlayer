import '../contracts/artist_repository.dart';
import '../daos/artists_dao.dart';
import '../database.dart';
import '../models/artist_record.dart';

class DriftArtistRepository implements ArtistRepository {
  DriftArtistRepository(this._artistsDao);

  final ArtistsDao _artistsDao;

  @override
  Future<void> createArtist({
    required String artistId,
    required String name,
    required String normalizedName,
    required int createdAt,
    required int updatedAt,
  }) async {
    await _artistsDao.createArtist(
      artistId: artistId,
      name: name,
      normalizedName: normalizedName,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  Future<ArtistRecord?> getById(String artistId) async {
    final artist = await _artistsDao.getById(artistId);
    return artist == null ? null : _toRecord(artist);
  }

  @override
  Future<List<ArtistRecord>> getByIds(List<String> artistIds) async {
    final artists = await _artistsDao.getByIds(artistIds);
    return artists.map(_toRecord).toList(growable: false);
  }

  @override
  Future<List<ArtistRecord>> getByNormalizedName(String normalizedName) async {
    final artists = await _artistsDao.getByNormalizedName(normalizedName);
    return artists.map(_toRecord).toList(growable: false);
  }

  @override
  Future<List<ArtistRecord>> getAll() async {
    final artists = await _artistsDao.getAll();
    return artists.map(_toRecord).toList(growable: false);
  }

  @override
  Future<bool> updateArtist({
    required String artistId,
    required String name,
    required String normalizedName,
    required int updatedAt,
  }) async {
    final updatedRows = await _artistsDao.updateArtist(
      artistId: artistId,
      name: name,
      normalizedName: normalizedName,
      updatedAt: updatedAt,
    );

    return updatedRows > 0;
  }

  @override
  Future<bool> deleteArtist(String artistId) async {
    final deletedRows = await _artistsDao.deleteArtist(artistId);
    return deletedRows > 0;
  }

  @override
  Future<int> countAll() => _artistsDao.countAll();

  ArtistRecord _toRecord(Artist artist) {
    return ArtistRecord(
      artistId: artist.artistId,
      name: artist.name,
      normalizedName: artist.normalizedName,
      createdAt: artist.createdAt,
      updatedAt: artist.updatedAt,
    );
  }
}
