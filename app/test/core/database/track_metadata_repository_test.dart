import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/track_metadata_repository.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/models/track_metadata_record.dart';
import 'package:local_music_player/core/database/repositories/drift_track_metadata_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late TrackMetadataRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_track_metadata_repository_test_',
    );

    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );

    repository = DriftTrackMetadataRepository(database.trackMetadataDao);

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

  Future<void> createArtworkAsset() {
    return database.artworkAssetsDao.createArtworkAsset(
      artworkAssetId: 'artwork-1',
      storagePath: 'artwork/artwork-1.jpg',
      mimeType: 'image/jpeg',
      createdAt: 1000,
    );
  }

  test('returns null when Track metadata does not exist', () async {
    final metadata = await repository.getByTrackId('missing-track');

    expect(metadata, isNull);
  });

  test('creates and reads complete user metadata with provenance', () async {
    await createTrack();
    await createArtworkAsset();

    await repository.replaceUserMetadata(
      trackId: 'track-1',
      title: 'User Title',
      year: 2025,
      genre: 'Rock',
      comment: 'User comment',
      artworkAssetId: 'artwork-1',
      updatedAt: 3000,
    );

    final metadata = await repository.getByTrackId('track-1');

    expect(metadata, isNotNull);
    expect(metadata!.trackId, 'track-1');

    expect(metadata.title, 'User Title');
    expect(metadata.titleOrigin, MetadataOrigin.user);
    expect(metadata.titleSourceAudioFileId, isNull);

    expect(metadata.year, 2025);
    expect(metadata.yearOrigin, MetadataOrigin.user);
    expect(metadata.yearSourceAudioFileId, isNull);

    expect(metadata.genre, 'Rock');
    expect(metadata.genreOrigin, MetadataOrigin.user);
    expect(metadata.genreSourceAudioFileId, isNull);

    expect(metadata.comment, 'User comment');
    expect(metadata.commentOrigin, MetadataOrigin.user);
    expect(metadata.commentSourceAudioFileId, isNull);

    expect(metadata.artworkAssetId, 'artwork-1');
    expect(metadata.artworkOrigin, MetadataOrigin.user);
    expect(metadata.artworkSourceAudioFileId, isNull);

    expect(metadata.updatedAt, 3000);
  });

  test('creates and reads embedded metadata with source provenance', () async {
    await createTrack();
    await createAudioFile();

    await repository.applyEmbeddedMetadata(
      trackId: 'track-1',
      sourceAudioFileId: 'audio-file-1',
      title: 'Embedded Title',
      year: 2024,
      genre: 'Jazz',
      comment: 'Embedded comment',
      updatedAt: 3000,
    );

    final metadata = await repository.getByTrackId('track-1');

    expect(metadata, isNotNull);

    expect(metadata!.title, 'Embedded Title');
    expect(metadata.titleOrigin, MetadataOrigin.embedded);
    expect(metadata.titleSourceAudioFileId, 'audio-file-1');

    expect(metadata.year, 2024);
    expect(metadata.yearOrigin, MetadataOrigin.embedded);
    expect(metadata.yearSourceAudioFileId, 'audio-file-1');

    expect(metadata.genre, 'Jazz');
    expect(metadata.genreOrigin, MetadataOrigin.embedded);
    expect(metadata.genreSourceAudioFileId, 'audio-file-1');

    expect(metadata.comment, 'Embedded comment');
    expect(metadata.commentOrigin, MetadataOrigin.embedded);
    expect(metadata.commentSourceAudioFileId, 'audio-file-1');

    expect(metadata.artworkAssetId, isNull);
    expect(metadata.artworkOrigin, isNull);
    expect(metadata.artworkSourceAudioFileId, isNull);
  });

  test('embedded metadata does not overwrite user-managed values', () async {
    await createTrack();
    await createAudioFile();

    await repository.replaceUserMetadata(
      trackId: 'track-1',
      title: 'User Title',
      year: 2020,
      updatedAt: 2500,
    );

    await repository.applyEmbeddedMetadata(
      trackId: 'track-1',
      sourceAudioFileId: 'audio-file-1',
      title: 'Embedded Title',
      year: 2025,
      genre: 'Rock',
      updatedAt: 3000,
    );

    final metadata = await repository.getByTrackId('track-1');

    expect(metadata, isNotNull);
    expect(metadata!.title, 'User Title');
    expect(metadata.titleOrigin, MetadataOrigin.user);
    expect(metadata.titleSourceAudioFileId, isNull);

    expect(metadata.year, 2020);
    expect(metadata.yearOrigin, MetadataOrigin.user);
    expect(metadata.yearSourceAudioFileId, isNull);

    expect(metadata.genre, 'Rock');
    expect(metadata.genreOrigin, MetadataOrigin.embedded);
    expect(metadata.genreSourceAudioFileId, 'audio-file-1');
  });

  test('replacing user metadata clears omitted fields', () async {
    await createTrack();

    await repository.replaceUserMetadata(
      trackId: 'track-1',
      title: 'Old Title',
      genre: 'Rock',
      updatedAt: 2000,
    );

    await repository.replaceUserMetadata(
      trackId: 'track-1',
      title: 'New Title',
      updatedAt: 3000,
    );

    final metadata = await repository.getByTrackId('track-1');

    expect(metadata, isNotNull);
    expect(metadata!.title, 'New Title');
    expect(metadata.titleOrigin, MetadataOrigin.user);

    expect(metadata.genre, isNull);
    expect(metadata.genreOrigin, isNull);
    expect(metadata.genreSourceAudioFileId, isNull);
  });

  test('re-reading embedded metadata clears omitted embedded fields', () async {
    await createTrack();
    await createAudioFile();

    await repository.applyEmbeddedMetadata(
      trackId: 'track-1',
      sourceAudioFileId: 'audio-file-1',
      title: 'Old Title',
      year: 2020,
      genre: 'Rock',
      updatedAt: 2000,
    );

    await repository.applyEmbeddedMetadata(
      trackId: 'track-1',
      sourceAudioFileId: 'audio-file-1',
      title: 'New Title',
      updatedAt: 3000,
    );

    final metadata = await repository.getByTrackId('track-1');

    expect(metadata, isNotNull);
    expect(metadata!.title, 'New Title');
    expect(metadata.titleOrigin, MetadataOrigin.embedded);
    expect(metadata.titleSourceAudioFileId, 'audio-file-1');

    expect(metadata.year, isNull);
    expect(metadata.yearOrigin, isNull);
    expect(metadata.yearSourceAudioFileId, isNull);

    expect(metadata.genre, isNull);
    expect(metadata.genreOrigin, isNull);
    expect(metadata.genreSourceAudioFileId, isNull);
  });

  test('rejects an Audio File belonging to another Track', () async {
    await createTrack();
    await createTrack(trackId: 'track-2');
    await createAudioFile(trackId: 'track-2');

    await expectLater(
      repository.applyEmbeddedMetadata(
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
      repository.applyEmbeddedMetadata(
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
      repository.replaceUserMetadata(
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
      repository.replaceUserMetadata(
        trackId: 'track-1',
        artworkAssetId: 'missing-artwork',
        updatedAt: 3000,
      ),
      throwsA(anything),
    );
  });
}
