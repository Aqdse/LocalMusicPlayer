import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_artwork_assets_dao_test_',
    );

    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );

    await database.customSelect('SELECT 1').get();
  });

  tearDown(() async {
    await database.close();

    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<int> createArtworkAsset({
    String artworkAssetId = 'artwork-1',
    String storagePath = 'artwork/artwork-1.jpg',
    String mimeType = 'image/jpeg',
    int createdAt = 1000,
    int? fileSize = 250000,
    int? width = 1000,
    int? height = 1000,
    String? contentHash = 'hash-1',
  }) {
    return database.artworkAssetsDao.createArtworkAsset(
      artworkAssetId: artworkAssetId,
      storagePath: storagePath,
      mimeType: mimeType,
      createdAt: createdAt,
      fileSize: fileSize,
      width: width,
      height: height,
      contentHash: contentHash,
    );
  }

  Future<void> createTrack({String trackId = 'track-1'}) {
    return database.tracksDao.createTrack(trackId: trackId, createdAt: 500);
  }

  Future<void> createAudioFile({
    String audioFileId = 'audio-file-1',
    String? trackId,
  }) {
    return database.audioFilesDao.createAudioFile(
      audioFileId: audioFileId,
      trackId: trackId,
      createdAt: 600,
      updatedAt: 600,
    );
  }

  Future<void> referenceFromAudioFileMetadata() async {
    await createAudioFile();

    await database.customStatement(
      'INSERT INTO audio_file_metadata '
      '(audio_file_id, artwork_asset_id, read_at) '
      'VALUES (?, ?, ?)',
      ['audio-file-1', 'artwork-1', 2000],
    );
  }

  Future<void> referenceFromTrackMetadata() async {
    await createTrack();

    await database.customStatement(
      'INSERT INTO track_metadata '
      '(track_id, artwork_asset_id, artwork_origin, updated_at) '
      'VALUES (?, ?, ?, ?)',
      ['track-1', 'artwork-1', 'user', 2000],
    );
  }

  test('creates an artwork asset with all properties', () async {
    await createArtworkAsset();

    final asset = await database.artworkAssetsDao.getById('artwork-1');

    expect(asset, isNotNull);
    expect(asset!.artworkAssetId, 'artwork-1');
    expect(asset.storagePath, 'artwork/artwork-1.jpg');
    expect(asset.mimeType, 'image/jpeg');
    expect(asset.fileSize, 250000);
    expect(asset.width, 1000);
    expect(asset.height, 1000);
    expect(asset.contentHash, 'hash-1');
    expect(asset.createdAt, 1000);
  });

  test('creates an artwork asset with optional properties absent', () async {
    await createArtworkAsset(
      fileSize: null,
      width: null,
      height: null,
      contentHash: null,
    );

    final asset = await database.artworkAssetsDao.getById('artwork-1');

    expect(asset, isNotNull);
    expect(asset!.fileSize, isNull);
    expect(asset.width, isNull);
    expect(asset.height, isNull);
    expect(asset.contentHash, isNull);
  });

  test('returns an artwork asset by ID', () async {
    await createArtworkAsset();

    final asset = await database.artworkAssetsDao.getById('artwork-1');

    expect(asset, isNotNull);
    expect(asset!.artworkAssetId, 'artwork-1');
  });

  test('returns null when artwork asset does not exist', () async {
    final asset = await database.artworkAssetsDao.getById('missing-artwork');

    expect(asset, isNull);
  });

  test('returns an artwork asset by storage path', () async {
    await createArtworkAsset();

    final asset = await database.artworkAssetsDao.getByStoragePath(
      'artwork/artwork-1.jpg',
    );

    expect(asset, isNotNull);
    expect(asset!.artworkAssetId, 'artwork-1');
  });

  test('returns null when storage path does not exist', () async {
    final asset = await database.artworkAssetsDao.getByStoragePath(
      'artwork/missing.jpg',
    );

    expect(asset, isNull);
  });

  test('returns all assets with the requested content hash', () async {
    await createArtworkAsset(
      artworkAssetId: 'artwork-1',
      storagePath: 'artwork/1.jpg',
      contentHash: 'shared-hash',
      createdAt: 1000,
    );

    await createArtworkAsset(
      artworkAssetId: 'artwork-2',
      storagePath: 'artwork/2.jpg',
      contentHash: 'shared-hash',
      createdAt: 2000,
    );

    await createArtworkAsset(
      artworkAssetId: 'artwork-3',
      storagePath: 'artwork/3.jpg',
      contentHash: 'another-hash',
      createdAt: 3000,
    );

    final assets = await database.artworkAssetsDao.getByContentHash(
      'shared-hash',
    );

    expect(assets, hasLength(2));
    expect(assets.map((asset) => asset.artworkAssetId).toList(), [
      'artwork-1',
      'artwork-2',
    ]);
  });

  test('returns an empty list when content hash is not found', () async {
    final assets = await database.artworkAssetsDao.getByContentHash(
      'missing-hash',
    );

    expect(assets, isEmpty);
  });

  test('returns all assets ordered by creation time and ID', () async {
    await createArtworkAsset(
      artworkAssetId: 'artwork-b',
      storagePath: 'artwork/b.jpg',
      createdAt: 2000,
    );

    await createArtworkAsset(
      artworkAssetId: 'artwork-a',
      storagePath: 'artwork/a.jpg',
      createdAt: 1000,
    );

    await createArtworkAsset(
      artworkAssetId: 'artwork-c',
      storagePath: 'artwork/c.jpg',
      createdAt: 2000,
    );

    final assets = await database.artworkAssetsDao.getAll();

    expect(assets.map((asset) => asset.artworkAssetId).toList(), [
      'artwork-a',
      'artwork-b',
      'artwork-c',
    ]);
  });

  test('returns zero references for an unused asset', () async {
    await createArtworkAsset();

    final count = await database.artworkAssetsDao.getReferenceCount(
      'artwork-1',
    );

    expect(count, 0);
  });

  test('counts references from audio file metadata', () async {
    await createArtworkAsset();
    await referenceFromAudioFileMetadata();

    final count = await database.artworkAssetsDao.getReferenceCount(
      'artwork-1',
    );

    expect(count, 1);
  });

  test('counts references from track metadata', () async {
    await createArtworkAsset();
    await referenceFromTrackMetadata();

    final count = await database.artworkAssetsDao.getReferenceCount(
      'artwork-1',
    );

    expect(count, 1);
  });

  test('deletes an artwork asset when it has no references', () async {
    await createArtworkAsset();

    final deleted = await database.artworkAssetsDao.deleteIfUnreferenced(
      'artwork-1',
    );

    expect(deleted, isTrue);

    final asset = await database.artworkAssetsDao.getById('artwork-1');

    expect(asset, isNull);
  });

  test(
    'does not delete an artwork asset referenced by audio file metadata',
    () async {
      await createArtworkAsset();
      await referenceFromAudioFileMetadata();

      final deleted = await database.artworkAssetsDao.deleteIfUnreferenced(
        'artwork-1',
      );

      expect(deleted, isFalse);

      final asset = await database.artworkAssetsDao.getById('artwork-1');

      expect(asset, isNotNull);
    },
  );

  test(
    'does not delete an artwork asset referenced by track metadata',
    () async {
      await createArtworkAsset();
      await referenceFromTrackMetadata();

      final deleted = await database.artworkAssetsDao.deleteIfUnreferenced(
        'artwork-1',
      );

      expect(deleted, isFalse);

      final asset = await database.artworkAssetsDao.getById('artwork-1');

      expect(asset, isNotNull);
    },
  );

  test('returns false when attempting to delete a missing asset', () async {
    final deleted = await database.artworkAssetsDao.deleteIfUnreferenced(
      'missing-artwork',
    );

    expect(deleted, isFalse);
  });

  test('rejects duplicate storage paths', () async {
    await createArtworkAsset();

    await expectLater(
      createArtworkAsset(
        artworkAssetId: 'artwork-2',
        storagePath: 'artwork/artwork-1.jpg',
      ),
      throwsA(anything),
    );
  });
}
