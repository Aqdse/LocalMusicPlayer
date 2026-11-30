import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_track_metadata_dao_test_',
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

  Future<void> createTrack({String trackId = 'track-1'}) {
    return database.tracksDao.createTrack(trackId: trackId, createdAt: 1000);
  }

  Future<void> createAudioFile({
    String audioFileId = 'audio-file-1',
    String? trackId = 'track-1',
  }) {
    return database.audioFilesDao.createAudioFile(
      audioFileId: audioFileId,
      trackId: trackId,
      createdAt: 2000,
      updatedAt: 2000,
    );
  }

  Future<void> createArtworkAsset({String artworkAssetId = 'artwork-1'}) {
    return database.artworkAssetsDao.createArtworkAsset(
      artworkAssetId: artworkAssetId,
      storagePath: 'artwork/$artworkAssetId.jpg',
      mimeType: 'image/jpeg',
      createdAt: 1000,
    );
  }

  test('saves complete user metadata with user provenance', () async {
    await createTrack();
    await createArtworkAsset();

    await database.trackMetadataDao.replaceUserMetadata(
      trackId: 'track-1',
      title: 'User Title',
      year: 2025,
      genre: 'Rock',
      comment: 'User comment',
      artworkAssetId: 'artwork-1',
      updatedAt: 3000,
    );

    final metadata = await database.trackMetadataDao.getByTrackId('track-1');

    expect(metadata, isNotNull);
    expect(metadata!.title, 'User Title');
    expect(metadata.titleOrigin, 'user');
    expect(metadata.titleSourceAudioFileId, isNull);
    expect(metadata.year, 2025);
    expect(metadata.yearOrigin, 'user');
    expect(metadata.yearSourceAudioFileId, isNull);
    expect(metadata.genre, 'Rock');
    expect(metadata.genreOrigin, 'user');
    expect(metadata.genreSourceAudioFileId, isNull);
    expect(metadata.comment, 'User comment');
    expect(metadata.commentOrigin, 'user');
    expect(metadata.commentSourceAudioFileId, isNull);
    expect(metadata.artworkAssetId, 'artwork-1');
    expect(metadata.artworkOrigin, 'user');
    expect(metadata.artworkSourceAudioFileId, isNull);
    expect(metadata.updatedAt, 3000);
  });

  test('stores embedded metadata with its source Audio File', () async {
    await createTrack();
    await createAudioFile();

    await database.trackMetadataDao.applyEmbeddedMetadata(
      trackId: 'track-1',
      sourceAudioFileId: 'audio-file-1',
      title: 'Embedded Title',
      year: 2024,
      genre: 'Jazz',
      comment: 'Embedded comment',
      updatedAt: 3000,
    );

    final metadata = await database.trackMetadataDao.getByTrackId('track-1');

    expect(metadata, isNotNull);
    expect(metadata!.title, 'Embedded Title');
    expect(metadata.titleOrigin, 'embedded');
    expect(metadata.titleSourceAudioFileId, 'audio-file-1');
    expect(metadata.year, 2024);
    expect(metadata.yearOrigin, 'embedded');
    expect(metadata.yearSourceAudioFileId, 'audio-file-1');
    expect(metadata.genre, 'Jazz');
    expect(metadata.genreOrigin, 'embedded');
    expect(metadata.genreSourceAudioFileId, 'audio-file-1');
    expect(metadata.comment, 'Embedded comment');
    expect(metadata.commentOrigin, 'embedded');
    expect(metadata.commentSourceAudioFileId, 'audio-file-1');
  });

  test('embedded metadata does not overwrite user values', () async {
    await createTrack();
    await createAudioFile();

    await database.trackMetadataDao.replaceUserMetadata(
      trackId: 'track-1',
      title: 'User Title',
      year: 2020,
      updatedAt: 2500,
    );

    await database.trackMetadataDao.applyEmbeddedMetadata(
      trackId: 'track-1',
      sourceAudioFileId: 'audio-file-1',
      title: 'Embedded Title',
      year: 2025,
      genre: 'Rock',
      updatedAt: 3000,
    );

    final metadata = await database.trackMetadataDao.getByTrackId('track-1');

    expect(metadata, isNotNull);
    expect(metadata!.title, 'User Title');
    expect(metadata.titleOrigin, 'user');
    expect(metadata.titleSourceAudioFileId, isNull);
    expect(metadata.year, 2020);
    expect(metadata.yearOrigin, 'user');
    expect(metadata.yearSourceAudioFileId, isNull);
    expect(metadata.genre, 'Rock');
    expect(metadata.genreOrigin, 'embedded');
    expect(metadata.genreSourceAudioFileId, 'audio-file-1');
  });

  test(
    're-reading embedded metadata replaces old values and clears missing ones',
    () async {
      await createTrack();
      await createAudioFile();

      await database.trackMetadataDao.applyEmbeddedMetadata(
        trackId: 'track-1',
        sourceAudioFileId: 'audio-file-1',
        title: 'Old Title',
        year: 2020,
        genre: 'Rock',
        updatedAt: 2500,
      );

      await database.trackMetadataDao.applyEmbeddedMetadata(
        trackId: 'track-1',
        sourceAudioFileId: 'audio-file-1',
        title: 'New Title',
        updatedAt: 3000,
      );

      final metadata = await database.trackMetadataDao.getByTrackId('track-1');

      expect(metadata, isNotNull);
      expect(metadata!.title, 'New Title');
      expect(metadata.titleOrigin, 'embedded');
      expect(metadata.titleSourceAudioFileId, 'audio-file-1');
      expect(metadata.year, isNull);
      expect(metadata.yearOrigin, isNull);
      expect(metadata.yearSourceAudioFileId, isNull);
      expect(metadata.genre, isNull);
      expect(metadata.genreOrigin, isNull);
      expect(metadata.genreSourceAudioFileId, isNull);
      expect(metadata.updatedAt, 3000);
    },
  );

  test('user metadata replacement clears fields supplied as null', () async {
    await createTrack();

    await database.trackMetadataDao.replaceUserMetadata(
      trackId: 'track-1',
      title: 'Old Title',
      genre: 'Rock',
      updatedAt: 2000,
    );

    await database.trackMetadataDao.replaceUserMetadata(
      trackId: 'track-1',
      title: 'New Title',
      updatedAt: 3000,
    );

    final metadata = await database.trackMetadataDao.getByTrackId('track-1');

    expect(metadata, isNotNull);
    expect(metadata!.title, 'New Title');
    expect(metadata.titleOrigin, 'user');
    expect(metadata.genre, isNull);
    expect(metadata.genreOrigin, isNull);
    expect(metadata.genreSourceAudioFileId, isNull);
  });

  test('returns null when Track metadata does not exist', () async {
    final metadata = await database.trackMetadataDao.getByTrackId(
      'missing-track',
    );

    expect(metadata, isNull);
  });

  test('rejects an Audio File belonging to another Track', () async {
    await createTrack();
    await createTrack(trackId: 'track-2');
    await createAudioFile(trackId: 'track-2');

    await expectLater(
      database.trackMetadataDao.applyEmbeddedMetadata(
        trackId: 'track-1',
        sourceAudioFileId: 'audio-file-1',
        title: 'Invalid Title',
        updatedAt: 3000,
      ),
      throwsArgumentError,
    );
  });

  test('rejects an unassigned Audio File as metadata source', () async {
    await createTrack();
    await createAudioFile(trackId: null);

    await expectLater(
      database.trackMetadataDao.applyEmbeddedMetadata(
        trackId: 'track-1',
        sourceAudioFileId: 'audio-file-1',
        title: 'Invalid Title',
        updatedAt: 3000,
      ),
      throwsArgumentError,
    );
  });

  test('rejects metadata for a non-existing Track', () async {
    await expectLater(
      database.trackMetadataDao.replaceUserMetadata(
        trackId: 'missing-track',
        title: 'Invalid Title',
        updatedAt: 3000,
      ),
      throwsA(anything),
    );
  });

  test('rejects a reference to a non-existing artwork asset', () async {
    await createTrack();

    await expectLater(
      database.trackMetadataDao.replaceUserMetadata(
        trackId: 'track-1',
        artworkAssetId: 'missing-artwork',
        updatedAt: 3000,
      ),
      throwsA(anything),
    );
  });

  test('deletes metadata automatically when its Track is deleted', () async {
    await createTrack();

    await database.trackMetadataDao.replaceUserMetadata(
      trackId: 'track-1',
      title: 'Test Title',
      updatedAt: 3000,
    );

    await database.customStatement('DELETE FROM tracks WHERE track_id = ?', [
      'track-1',
    ]);

    final metadata = await database.trackMetadataDao.getByTrackId('track-1');

    expect(metadata, isNull);
  });
}
