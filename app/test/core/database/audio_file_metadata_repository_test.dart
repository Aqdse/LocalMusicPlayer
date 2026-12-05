import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/audio_file_metadata_repository.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/repositories/drift_audio_file_metadata_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late AudioFileMetadataRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_audio_file_metadata_repository_test_',
    );

    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );

    repository = DriftAudioFileMetadataRepository(
      database.audioFileMetadataDao,
    );

    await database.customSelect('SELECT 1').get();
  });

  tearDown(() async {
    await database.close();

    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<void> createAudioFile() {
    return database.audioFilesDao.createAudioFile(
      audioFileId: 'audio-file-1',
      createdAt: 1000,
      updatedAt: 1000,
    );
  }

  Future<void> createArtworkAsset() {
    return database.artworkAssetsDao.createArtworkAsset(
      artworkAssetId: 'artwork-1',
      storagePath: 'artwork/artwork-1.jpg',
      mimeType: 'image/jpeg',
      createdAt: 1000,
    );
  }

  test('creates and reads a complete metadata record', () async {
    await createAudioFile();
    await createArtworkAsset();

    await repository.upsertMetadata(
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

    final metadata = await repository.getByAudioFileId('audio-file-1');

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

  test('replaces the complete metadata snapshot', () async {
    await createAudioFile();

    await repository.upsertMetadata(
      audioFileId: 'audio-file-1',
      title: 'Old Title',
      artist: 'Old Artist',
      album: 'Old Album',
      year: 2020,
      extraMetadataJson: '{"version":1}',
      readAt: 2000,
    );

    await repository.upsertMetadata(
      audioFileId: 'audio-file-1',
      title: 'New Title',
      readAt: 3000,
    );

    final metadata = await repository.getByAudioFileId('audio-file-1');

    expect(metadata, isNotNull);
    expect(metadata!.title, 'New Title');
    expect(metadata.artist, isNull);
    expect(metadata.album, isNull);
    expect(metadata.year, isNull);
    expect(metadata.extraMetadataJson, isNull);
    expect(metadata.readAt, 3000);
  });

  test('returns null when metadata does not exist', () async {
    final metadata = await repository.getByAudioFileId('missing-audio-file');

    expect(metadata, isNull);
  });

  test('deletes metadata without deleting the Audio File', () async {
    await createAudioFile();

    await repository.upsertMetadata(
      audioFileId: 'audio-file-1',
      title: 'Test Track',
      readAt: 2000,
    );

    final deleted = await repository.deleteByAudioFileId('audio-file-1');

    expect(deleted, isTrue);

    final metadata = await repository.getByAudioFileId('audio-file-1');
    final audioFile = await database.audioFilesDao.getById('audio-file-1');

    expect(metadata, isNull);
    expect(audioFile, isNotNull);
  });

  test('returns false when deleting non-existing metadata', () async {
    final deleted = await repository.deleteByAudioFileId('missing-audio-file');

    expect(deleted, isFalse);
  });
}
