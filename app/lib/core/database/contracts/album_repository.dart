import '../models/album_artist_record.dart';
import '../models/album_record.dart';

abstract interface class AlbumRepository {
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
  });

  Future<AlbumRecord?> getById(String albumId);

  Future<List<AlbumRecord>> getByIds(List<String> albumIds);

  Future<List<AlbumRecord>> getByNormalizedTitle(String normalizedTitle);

  Future<List<AlbumRecord>> getAll();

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
  });

  Future<bool> deleteAlbum(String albumId);

  Future<void> addAlbumArtist({
    required String albumId,
    required String artistId,
    required String role,
    int position = 0,
  });

  Future<List<AlbumArtistRecord>> getArtistsForAlbum(String albumId);

  Future<bool> updateAlbumArtistPosition({
    required String albumId,
    required String artistId,
    required String role,
    required int position,
  });

  Future<bool> removeAlbumArtist({
    required String albumId,
    required String artistId,
    required String role,
  });

  Future<int> countAll();
}
