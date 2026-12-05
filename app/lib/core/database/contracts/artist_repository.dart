import '../models/artist_record.dart';

abstract interface class ArtistRepository {
  Future<void> createArtist({
    required String artistId,
    required String name,
    required String normalizedName,
    required int createdAt,
    required int updatedAt,
  });

  Future<ArtistRecord?> getById(String artistId);

  Future<List<ArtistRecord>> getByIds(List<String> artistIds);

  Future<List<ArtistRecord>> getByNormalizedName(String normalizedName);

  Future<List<ArtistRecord>> getAll();

  Future<bool> updateArtist({
    required String artistId,
    required String name,
    required String normalizedName,
    required int updatedAt,
  });

  Future<bool> deleteArtist(String artistId);

  Future<int> countAll();
}
