import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/audio_file_repository.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/repositories/drift_audio_file_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late AudioFileRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_audio_file_operations_test_',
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

  test('assigns an Audio File to a Track and can unassign it', () async {
    await createTrack();
    await createAudioFile();

    final assigned = await repository.setTrack(
      audioFileId: 'audio-file-1',
      trackId: 'track-1',
      updatedAt: 3000,
    );

    final assignedFile = await repository.getById('audio-file-1');

    expect(assigned, isTrue);
    expect(assignedFile!.trackId, 'track-1');
    expect(assignedFile.updatedAt, 3000);

    final unassigned = await repository.setTrack(
      audioFileId: 'audio-file-1',
      trackId: null,
      updatedAt: 4000,
    );

    final unassignedFile = await repository.getById('audio-file-1');

    expect(unassigned, isTrue);
    expect(unassignedFile!.trackId, isNull);
    expect(unassignedFile.updatedAt, 4000);
  });

  test('setTrack returns false for a missing Audio File', () async {
    final result = await repository.setTrack(
      audioFileId: 'missing-audio-file',
      trackId: null,
      updatedAt: 3000,
    );

    expect(result, isFalse);
  });

  test('setTrack rejects a non-existing Track', () async {
    await createAudioFile();

    await expectLater(
      repository.setTrack(
        audioFileId: 'audio-file-1',
        trackId: 'missing-track',
        updatedAt: 3000,
      ),
      throwsA(anything),
    );

    final audioFile = await repository.getById('audio-file-1');

    expect(audioFile, isNotNull);
    expect(audioFile!.trackId, isNull);
  });

  test('updates and clears technical properties', () async {
    await createAudioFile(createdAt: 2000, updatedAt: 2000);

    await repository.setFingerprint(
      audioFileId: 'audio-file-1',
      fingerprintValue: 'fingerprint-data',
      fingerprintAlgorithm: 'chromaprint',
      fingerprintVersion: '1',
      fingerprintedAt: 2500,
    );

    final result = await repository.updateTechnicalProperties(
      audioFileId: 'audio-file-1',
      fileSize: 30000000,
      modifiedAt: 3500,
      format: 'FLAC',
      codec: 'FLAC',
      durationMs: 240000,
      bitrate: 950000,
      sampleRate: 96000,
      channels: 2,
      bitDepth: 24,
      updatedAt: 4000,
    );

    final updatedFile = await repository.getById('audio-file-1');

    expect(result, isTrue);
    expect(updatedFile!.fileSize, 30000000);
    expect(updatedFile.modifiedAt, 3500);
    expect(updatedFile.format, 'FLAC');
    expect(updatedFile.codec, 'FLAC');
    expect(updatedFile.durationMs, 240000);
    expect(updatedFile.bitrate, 950000);
    expect(updatedFile.sampleRate, 96000);
    expect(updatedFile.channels, 2);
    expect(updatedFile.bitDepth, 24);
    expect(updatedFile.updatedAt, 4000);
    expect(updatedFile.createdAt, 2000);

    expect(updatedFile.fingerprintValue, 'fingerprint-data');
    expect(updatedFile.fingerprintAlgorithm, 'chromaprint');
    expect(updatedFile.fingerprintVersion, '1');
    expect(updatedFile.fingerprintedAt, 2500);

    final cleared = await repository.updateTechnicalProperties(
      audioFileId: 'audio-file-1',
      fileSize: null,
      modifiedAt: null,
      format: null,
      codec: null,
      durationMs: null,
      bitrate: null,
      sampleRate: null,
      channels: null,
      bitDepth: null,
      updatedAt: 5000,
    );

    final clearedFile = await repository.getById('audio-file-1');

    expect(cleared, isTrue);
    expect(clearedFile!.fileSize, isNull);
    expect(clearedFile.modifiedAt, isNull);
    expect(clearedFile.format, isNull);
    expect(clearedFile.codec, isNull);
    expect(clearedFile.durationMs, isNull);
    expect(clearedFile.bitrate, isNull);
    expect(clearedFile.sampleRate, isNull);
    expect(clearedFile.channels, isNull);
    expect(clearedFile.bitDepth, isNull);
    expect(clearedFile.updatedAt, 5000);
  });

  test(
    'updateTechnicalProperties returns false for a missing Audio File',
    () async {
      final result = await repository.updateTechnicalProperties(
        audioFileId: 'missing-audio-file',
        fileSize: null,
        modifiedAt: null,
        format: null,
        codec: null,
        durationMs: null,
        bitrate: null,
        sampleRate: null,
        channels: null,
        bitDepth: null,
        updatedAt: 3000,
      );

      expect(result, isFalse);
    },
  );

  test('finds Audio Files by the complete fingerprint', () async {
    await createAudioFile(audioFileId: 'matching-1', createdAt: 2000);
    await createAudioFile(audioFileId: 'matching-2', createdAt: 3000);
    await createAudioFile(audioFileId: 'different-algorithm', createdAt: 4000);
    await createAudioFile(audioFileId: 'different-version', createdAt: 5000);

    await repository.setFingerprint(
      audioFileId: 'matching-1',
      fingerprintValue: 'same-fingerprint',
      fingerprintAlgorithm: 'chromaprint',
      fingerprintVersion: '1',
      fingerprintedAt: 6000,
    );

    await repository.setFingerprint(
      audioFileId: 'matching-2',
      fingerprintValue: 'same-fingerprint',
      fingerprintAlgorithm: 'chromaprint',
      fingerprintVersion: '1',
      fingerprintedAt: 6000,
    );

    await repository.setFingerprint(
      audioFileId: 'different-algorithm',
      fingerprintValue: 'same-fingerprint',
      fingerprintAlgorithm: 'other-algorithm',
      fingerprintVersion: '1',
      fingerprintedAt: 6000,
    );

    await repository.setFingerprint(
      audioFileId: 'different-version',
      fingerprintValue: 'same-fingerprint',
      fingerprintAlgorithm: 'chromaprint',
      fingerprintVersion: '2',
      fingerprintedAt: 6000,
    );

    final matches = await repository.findByFingerprint(
      fingerprintValue: 'same-fingerprint',
      fingerprintAlgorithm: 'chromaprint',
      fingerprintVersion: '1',
    );

    expect(matches, hasLength(2));
    expect(matches.map((file) => file.audioFileId).toList(), [
      'matching-1',
      'matching-2',
    ]);
  });

  test('findByFingerprint returns an empty list without matches', () async {
    await createAudioFile();

    final matches = await repository.findByFingerprint(
      fingerprintValue: 'unknown-fingerprint',
      fingerprintAlgorithm: 'chromaprint',
      fingerprintVersion: '1',
    );

    expect(matches, isEmpty);
  });
}
