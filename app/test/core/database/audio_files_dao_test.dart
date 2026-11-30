import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_audio_files_dao_test_',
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

  Future<void> createTrack({String trackId = 'track-1', int createdAt = 1000}) {
    return database.tracksDao.createTrack(
      trackId: trackId,
      createdAt: createdAt,
    );
  }

  Future<void> createAudioFile({
    String audioFileId = 'audio-file-1',
    String? trackId,
    int createdAt = 2000,
    int updatedAt = 2000,
  }) {
    return database.audioFilesDao.createAudioFile(
      audioFileId: audioFileId,
      trackId: trackId,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  test('creates an Audio File Object without a Track ID', () async {
    await createAudioFile();

    final audioFile = await database.audioFilesDao.getById('audio-file-1');

    expect(audioFile, isNotNull);
    expect(audioFile!.audioFileId, 'audio-file-1');
    expect(audioFile.trackId, isNull);
    expect(audioFile.createdAt, 2000);
    expect(audioFile.updatedAt, 2000);
  });

  test('creates an Audio File Object with an existing Track ID', () async {
    await createTrack();

    await createAudioFile(trackId: 'track-1');

    final audioFile = await database.audioFilesDao.getById('audio-file-1');

    expect(audioFile, isNotNull);
    expect(audioFile!.trackId, 'track-1');
  });

  test('stores technical audio file properties', () async {
    await createAudioFile(audioFileId: 'audio-file-technical');

    await database.audioFilesDao.createAudioFile(
      audioFileId: 'audio-file-properties',
      createdAt: 3000,
      updatedAt: 4000,
      fileSize: 25000000,
      modifiedAt: 2500,
      format: 'FLAC',
      codec: 'FLAC',
      durationMs: 215000,
      bitrate: 920000,
      sampleRate: 44100,
      channels: 2,
      bitDepth: 16,
    );

    final audioFile = await database.audioFilesDao.getById(
      'audio-file-properties',
    );

    expect(audioFile, isNotNull);
    expect(audioFile!.fileSize, 25000000);
    expect(audioFile.modifiedAt, 2500);
    expect(audioFile.format, 'FLAC');
    expect(audioFile.codec, 'FLAC');
    expect(audioFile.durationMs, 215000);
    expect(audioFile.bitrate, 920000);
    expect(audioFile.sampleRate, 44100);
    expect(audioFile.channels, 2);
    expect(audioFile.bitDepth, 16);
    expect(audioFile.createdAt, 3000);
    expect(audioFile.updatedAt, 4000);
  });

  test('returns null when Audio File Object does not exist', () async {
    final audioFile = await database.audioFilesDao.getById(
      'missing-audio-file',
    );

    expect(audioFile, isNull);
  });

  test('returns all Audio File Objects associated with a Track', () async {
    await createTrack();

    await createAudioFile(
      audioFileId: 'audio-file-1',
      trackId: 'track-1',
      createdAt: 2000,
    );

    await createAudioFile(
      audioFileId: 'audio-file-2',
      trackId: 'track-1',
      createdAt: 3000,
    );

    await createAudioFile(audioFileId: 'audio-file-3', createdAt: 4000);

    final audioFiles = await database.audioFilesDao.getForTrack('track-1');

    expect(audioFiles, hasLength(2));
    expect(audioFiles.map((file) => file.audioFileId).toList(), [
      'audio-file-1',
      'audio-file-2',
    ]);
  });

  test('returns an empty list when Track has no Audio File Objects', () async {
    await createTrack();

    final audioFiles = await database.audioFilesDao.getForTrack('track-1');

    expect(audioFiles, isEmpty);
  });

  test('returns only Audio File Objects without a Track ID', () async {
    await createTrack();

    await createAudioFile(audioFileId: 'unassigned-1', createdAt: 2000);

    await createAudioFile(
      audioFileId: 'assigned-1',
      trackId: 'track-1',
      createdAt: 3000,
    );

    await createAudioFile(audioFileId: 'unassigned-2', createdAt: 4000);

    final audioFiles = await database.audioFilesDao.getUnassigned();

    expect(audioFiles, hasLength(2));
    expect(audioFiles.map((file) => file.audioFileId).toList(), [
      'unassigned-1',
      'unassigned-2',
    ]);
    expect(audioFiles.every((file) => file.trackId == null), isTrue);
  });

  test('rejects a reference to a non-existing Track', () async {
    expect(() => createAudioFile(trackId: 'missing-track'), throwsA(anything));
  });
}
