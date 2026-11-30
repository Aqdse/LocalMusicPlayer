import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_audio_file_metadata_dao_test_',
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

  Future<int> createAudioFile({String audioFileId = 'audio-file-1'}) {
    return database.audioFilesDao.createAudioFile(
      audioFileId: audioFileId,
      createdAt: 1000,
      updatedAt: 1000,
    );
  }

  Future<int> createArtworkAsset({String artworkAssetId = 'artwork-1'}) {
    return database.artworkAssetsDao.createArtworkAsset(
      artworkAssetId: artworkAssetId,
      storagePath: 'artwork/$artworkAssetId.jpg',
      mimeType: 'image/jpeg',
      createdAt: 1000,
    );
  }

  test('saves metadata with all properties', () async {
    await createAudioFile();
    await createArtworkAsset();

    await database.audioFileMetadataDao.upsertMetadata(
      audioFileId: 'audio-file-1',
      title: 'Test Track',
      artist: 'Test Artist',
      album: 'Test Album',
      trackNumber: 3,
      trackTotal: 12,
      year: 2025,
      artworkAssetId: 'artwork-1',
      coverMimeType: 'image/jpeg',
      coverType: 'front',
      extraMetadataJson: '{"genre":"Rock"}',
      readAt: 2000,
    );

    final metadata = await database.audioFileMetadataDao.getByAudioFileId(
      'audio-file-1',
    );

    expect(metadata, isNotNull);
    expect(metadata!.audioFileId, 'audio-file-1');
    expect(metadata.title, 'Test Track');
    expect(metadata.artist, 'Test Artist');
    expect(metadata.album, 'Test Album');
    expect(metadata.trackNumber, 3);
    expect(metadata.trackTotal, 12);
    expect(metadata.year, 2025);
    expect(metadata.artworkAssetId, 'artwork-1');
    expect(metadata.coverMimeType, 'image/jpeg');
    expect(metadata.coverType, 'front');
    expect(metadata.extraMetadataJson, '{"genre":"Rock"}');
    expect(metadata.readAt, 2000);
  });

  test('saves metadata when optional properties are absent', () async {
    await createAudioFile();

    await database.audioFileMetadataDao.upsertMetadata(
      audioFileId: 'audio-file-1',
      readAt: 2000,
    );

    final metadata = await database.audioFileMetadataDao.getByAudioFileId(
      'audio-file-1',
    );

    expect(metadata, isNotNull);
    expect(metadata!.title, isNull);
    expect(metadata.artist, isNull);
    expect(metadata.album, isNull);
    expect(metadata.trackNumber, isNull);
    expect(metadata.trackTotal, isNull);
    expect(metadata.year, isNull);
    expect(metadata.artworkAssetId, isNull);
    expect(metadata.coverMimeType, isNull);
    expect(metadata.coverType, isNull);
    expect(metadata.extraMetadataJson, isNull);
    expect(metadata.readAt, 2000);
  });

  test('returns null when metadata does not exist', () async {
    final metadata = await database.audioFileMetadataDao.getByAudioFileId(
      'missing-audio-file',
    );

    expect(metadata, isNull);
  });

  test('updates existing metadata when the file is read again', () async {
    await createAudioFile();

    await database.audioFileMetadataDao.upsertMetadata(
      audioFileId: 'audio-file-1',
      title: 'Old Title',
      artist: 'Old Artist',
      album: 'Old Album',
      year: 2020,
      extraMetadataJson: '{"version":1}',
      readAt: 2000,
    );

    await database.audioFileMetadataDao.upsertMetadata(
      audioFileId: 'audio-file-1',
      title: 'New Title',
      artist: 'New Artist',
      readAt: 3000,
    );

    final metadata = await database.audioFileMetadataDao.getByAudioFileId(
      'audio-file-1',
    );

    expect(metadata, isNotNull);
    expect(metadata!.title, 'New Title');
    expect(metadata.artist, 'New Artist');
    expect(metadata.album, isNull);
    expect(metadata.year, isNull);
    expect(metadata.extraMetadataJson, isNull);
    expect(metadata.readAt, 3000);
  });

  test('rejects metadata for a non-existing Audio File Object', () async {
    await expectLater(
      database.audioFileMetadataDao.upsertMetadata(
        audioFileId: 'missing-audio-file',
        readAt: 2000,
      ),
      throwsA(anything),
    );
  });

  test('rejects a reference to a non-existing artwork asset', () async {
    await createAudioFile();

    await expectLater(
      database.audioFileMetadataDao.upsertMetadata(
        audioFileId: 'audio-file-1',
        artworkAssetId: 'missing-artwork',
        readAt: 2000,
      ),
      throwsA(anything),
    );
  });

  test('rejects an invalid track number', () async {
    await createAudioFile();

    await expectLater(
      database.audioFileMetadataDao.upsertMetadata(
        audioFileId: 'audio-file-1',
        trackNumber: 0,
        readAt: 2000,
      ),
      throwsA(anything),
    );
  });

  test('deletes metadata for an Audio File Object', () async {
    await createAudioFile();

    await database.audioFileMetadataDao.upsertMetadata(
      audioFileId: 'audio-file-1',
      title: 'Test Track',
      readAt: 2000,
    );

    final deleted = await database.audioFileMetadataDao.deleteByAudioFileId(
      'audio-file-1',
    );

    expect(deleted, isTrue);

    final metadata = await database.audioFileMetadataDao.getByAudioFileId(
      'audio-file-1',
    );

    expect(metadata, isNull);
  });

  test('returns false when deleting non-existing metadata', () async {
    final deleted = await database.audioFileMetadataDao.deleteByAudioFileId(
      'missing-audio-file',
    );

    expect(deleted, isFalse);
  });

  test(
    'deletes metadata automatically when Audio File Object is deleted',
    () async {
      await createAudioFile();

      await database.audioFileMetadataDao.upsertMetadata(
        audioFileId: 'audio-file-1',
        title: 'Test Track',
        readAt: 2000,
      );

      await (database.delete(
            database.audioFiles,
          )..where((audioFile) => audioFile.audioFileId.equals('audio-file-1')))
          .go();

      final metadata = await database.audioFileMetadataDao.getByAudioFileId(
        'audio-file-1',
      );

      expect(metadata, isNull);
    },
  );
}
