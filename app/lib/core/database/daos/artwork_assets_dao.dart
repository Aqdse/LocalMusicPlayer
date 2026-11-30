import 'package:drift/drift.dart';

import '../database.dart';

class ArtworkAssetsDao extends DatabaseAccessor<AppDatabase> {
  ArtworkAssetsDao(super.attachedDatabase);

  /// Creates a database record for an artwork asset.
  ///
  /// This operation does not create, copy, move or modify
  /// the physical image file.
  Future<int> createArtworkAsset({
    required String artworkAssetId,
    required String storagePath,
    required String mimeType,
    required int createdAt,
    int? fileSize,
    int? width,
    int? height,
    String? contentHash,
  }) {
    return attachedDatabase
        .into(attachedDatabase.artworkAssets)
        .insert(
          ArtworkAssetsCompanion.insert(
            artworkAssetId: artworkAssetId,
            storagePath: storagePath,
            mimeType: mimeType,
            fileSize: Value(fileSize),
            width: Value(width),
            height: Value(height),
            contentHash: Value(contentHash),
            createdAt: createdAt,
          ),
        );
  }

  /// Returns an artwork asset by its ID,
  /// or null if it does not exist.
  Future<ArtworkAsset?> getById(String artworkAssetId) {
    return (attachedDatabase.select(attachedDatabase.artworkAssets)
          ..where((asset) => asset.artworkAssetId.equals(artworkAssetId)))
        .getSingleOrNull();
  }

  /// Returns an artwork asset by its storage path,
  /// or null if it does not exist.
  Future<ArtworkAsset?> getByStoragePath(String storagePath) {
    return (attachedDatabase.select(attachedDatabase.artworkAssets)
          ..where((asset) => asset.storagePath.equals(storagePath)))
        .getSingleOrNull();
  }

  /// Returns all artwork assets with the requested content hash.
  ///
  /// Multiple assets may have the same content hash.
  /// Results are ordered by creation time, then by asset ID.
  Future<List<ArtworkAsset>> getByContentHash(String contentHash) {
    return (attachedDatabase.select(attachedDatabase.artworkAssets)
          ..where((asset) => asset.contentHash.equals(contentHash))
          ..orderBy([
            (asset) => OrderingTerm.asc(asset.createdAt),
            (asset) => OrderingTerm.asc(asset.artworkAssetId),
          ]))
        .get();
  }

  /// Returns all artwork assets.
  ///
  /// Results are ordered by creation time, then by asset ID.
  Future<List<ArtworkAsset>> getAll() {
    return (attachedDatabase.select(attachedDatabase.artworkAssets)..orderBy([
          (asset) => OrderingTerm.asc(asset.createdAt),
          (asset) => OrderingTerm.asc(asset.artworkAssetId),
        ]))
        .get();
  }

  /// Returns the number of database records referencing this asset.
  ///
  /// References are stored in:
  /// - audio_file_metadata
  /// - track_metadata
  Future<int> getReferenceCount(String artworkAssetId) async {
    final result = await attachedDatabase
        .customSelect(
          'SELECT '
          '(SELECT COUNT(*) FROM audio_file_metadata '
          'WHERE artwork_asset_id = ?) + '
          '(SELECT COUNT(*) FROM track_metadata '
          'WHERE artwork_asset_id = ?) AS reference_count',
          variables: [
            Variable<String>(artworkAssetId),
            Variable<String>(artworkAssetId),
          ],
          readsFrom: {
            attachedDatabase.audioFileMetadata,
            attachedDatabase.trackMetadata,
          },
        )
        .getSingle();

    return result.read<int>('reference_count');
  }

  /// Deletes an artwork asset only when it has no database references.
  ///
  /// The reference check and deletion are performed in one transaction.
  ///
  /// Returns false if the asset does not exist or is still referenced.
  ///
  /// This operation does not delete the physical image file.
  Future<bool> deleteIfUnreferenced(String artworkAssetId) {
    return attachedDatabase.transaction(() async {
      final referenceCount = await getReferenceCount(artworkAssetId);

      if (referenceCount > 0) {
        return false;
      }

      final deletedCount = await (attachedDatabase.delete(
        attachedDatabase.artworkAssets,
      )..where((asset) => asset.artworkAssetId.equals(artworkAssetId))).go();

      return deletedCount > 0;
    });
  }
}
