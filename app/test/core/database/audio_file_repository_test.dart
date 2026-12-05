import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/audio_file_repository.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/models/audio_file_record.dart';
import 'package:local_music_player/core/database/repositories/drift_audio_file_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late AudioFileRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_audio_file_repository_test_',
    );

    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );

    repository = DriftAudioFileRepository(database.audioFilesDao);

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
    String? trackId,
    int createdAt = 2000,
    int updatedAt = 2000,
  }) {
    return repository.createAudioFile(
      audioFileId: audioFileId,
      trackId: trackId,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  test('creates an Audio File without a Track', () async {
    await createAudioFile();

    final audioFile = await repository.getById('audio-file-1');

    expect(audioFile, isA<AudioFileRecord>());
    expect(audioFile!.audioFileId, 'audio-file-1');
    expect(audioFile.trackId, isNull);
    expect(audioFile.createdAt, 2000);
    expect(audioFile.updatedAt, 2000);
  });

  test('creates an Audio File with an existing Track', () async {
    await createTrack();

    await createAudioFile(trackId: 'track-1');

    final audioFile = await repository.getById('audio-file-1');

    expect(audioFile, isNotNull);
    expect(audioFile!.trackId, 'track-1');
  });

  test('stores technical properties', () async {
    await repository.createAudioFile(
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

    final audioFile = await repository.getById('audio-file-properties');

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

  test('returns null for a missing Audio File', () async {
    final audioFile = await repository.getById('missing-audio-file');

    expect(audioFile, isNull);
  });

  test('returns Audio Files associated with a Track', () async {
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

    final audioFiles = await repository.getForTrack('track-1');

    expect(audioFiles, hasLength(2));
    expect(audioFiles.map((file) => file.audioFileId).toList(), [
      'audio-file-1',
      'audio-file-2',
    ]);
  });

  test('returns an empty list when a Track has no Audio Files', () async {
    await createTrack();

    final audioFiles = await repository.getForTrack('track-1');

    expect(audioFiles, isEmpty);
  });

  test('returns only Audio Files without a Track', () async {
    await createTrack();

    await createAudioFile(audioFileId: 'unassigned-1', createdAt: 2000);

    await createAudioFile(
      audioFileId: 'assigned-1',
      trackId: 'track-1',
      createdAt: 3000,
    );

    await createAudioFile(audioFileId: 'unassigned-2', createdAt: 4000);

    final audioFiles = await repository.getUnassigned();

    expect(audioFiles, hasLength(2));
    expect(audioFiles.map((file) => file.audioFileId).toList(), [
      'unassigned-1',
      'unassigned-2',
    ]);
    expect(audioFiles.every((file) => file.trackId == null), isTrue);
  });

  test('stores and replaces a complete fingerprint', () async {
    await createAudioFile();

    final firstResult = await repository.setFingerprint(
      audioFileId: 'audio-file-1',
      fingerprintValue: 'old-fingerprint',
      fingerprintAlgorithm: 'algorithm-a',
      fingerprintVersion: '1',
      fingerprintedAt: 5000,
    );

    final secondResult = await repository.setFingerprint(
      audioFileId: 'audio-file-1',
      fingerprintValue: 'new-fingerprint',
      fingerprintAlgorithm: 'algorithm-b',
      fingerprintVersion: '2',
      fingerprintedAt: 6000,
    );

    final audioFile = await repository.getById('audio-file-1');

    expect(firstResult, isTrue);
    expect(secondResult, isTrue);
    expect(audioFile!.fingerprintValue, 'new-fingerprint');
    expect(audioFile.fingerprintAlgorithm, 'algorithm-b');
    expect(audioFile.fingerprintVersion, '2');
    expect(audioFile.fingerprintedAt, 6000);
  });

  test('clears all fingerprint fields together', () async {
    await createAudioFile();

    await repository.setFingerprint(
      audioFileId: 'audio-file-1',
      fingerprintValue: 'fingerprint-data',
      fingerprintAlgorithm: 'chromaprint',
      fingerprintVersion: '1',
      fingerprintedAt: 5000,
    );

    final result = await repository.clearFingerprint('audio-file-1');
    final audioFile = await repository.getById('audio-file-1');

    expect(result, isTrue);
    expect(audioFile!.fingerprintValue, isNull);
    expect(audioFile.fingerprintAlgorithm, isNull);
    expect(audioFile.fingerprintVersion, isNull);
    expect(audioFile.fingerprintedAt, isNull);
  });

  test(
    'fingerprint operations return false for a missing Audio File',
    () async {
      final setResult = await repository.setFingerprint(
        audioFileId: 'missing-audio-file',
        fingerprintValue: 'fingerprint-data',
        fingerprintAlgorithm: 'chromaprint',
        fingerprintVersion: '1',
        fingerprintedAt: 5000,
      );

      final clearResult = await repository.clearFingerprint(
        'missing-audio-file',
      );

      expect(setResult, isFalse);
      expect(clearResult, isFalse);
    },
  );

  test('deletes an Audio File record without deleting its Track', () async {
    await createTrack();
    await createAudioFile(trackId: 'track-1');

    final deleted = await repository.deleteAudioFile('audio-file-1');

    final audioFile = await repository.getById('audio-file-1');
    final track = await database.tracksDao.getById('track-1');

    expect(deleted, isTrue);
    expect(audioFile, isNull);
    expect(track, isNotNull);
  });

  test('returns false when deleting a missing Audio File', () async {
    final deleted = await repository.deleteAudioFile('missing-audio-file');

    expect(deleted, isFalse);
  });

  test('does not delete an Audio File referenced by a preference', () async {
    await createTrack();
    await createAudioFile(trackId: 'track-1');

    await database.trackAudioFilePreferencesDao.setPreference(
      trackId: 'track-1',
      audioFileId: 'audio-file-1',
      selectedAt: 3000,
    );

    await expectLater(
      repository.deleteAudioFile('audio-file-1'),
      throwsA(anything),
    );

    final audioFile = await repository.getById('audio-file-1');

    expect(audioFile, isNotNull);
  });
}
