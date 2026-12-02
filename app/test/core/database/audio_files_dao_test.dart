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

  test('stores a complete fingerprint', () async {
    await createAudioFile();

    final updatedRows = await database.audioFilesDao.setFingerprint(
      audioFileId: 'audio-file-1',
      fingerprintValue: 'fingerprint-data',
      fingerprintAlgorithm: 'chromaprint',
      fingerprintVersion: '1',
      fingerprintedAt: 5000,
    );

    final audioFile = await database.audioFilesDao.getById('audio-file-1');

    expect(updatedRows, 1);
    expect(audioFile!.fingerprintValue, 'fingerprint-data');
    expect(audioFile.fingerprintAlgorithm, 'chromaprint');
    expect(audioFile.fingerprintVersion, '1');
    expect(audioFile.fingerprintedAt, 5000);
  });

  test('replaces an existing fingerprint completely', () async {
    await createAudioFile();

    await database.audioFilesDao.setFingerprint(
      audioFileId: 'audio-file-1',
      fingerprintValue: 'old-fingerprint',
      fingerprintAlgorithm: 'algorithm-a',
      fingerprintVersion: '1',
      fingerprintedAt: 5000,
    );

    await database.audioFilesDao.setFingerprint(
      audioFileId: 'audio-file-1',
      fingerprintValue: 'new-fingerprint',
      fingerprintAlgorithm: 'algorithm-b',
      fingerprintVersion: '2',
      fingerprintedAt: 6000,
    );

    final audioFile = await database.audioFilesDao.getById('audio-file-1');

    expect(audioFile!.fingerprintValue, 'new-fingerprint');
    expect(audioFile.fingerprintAlgorithm, 'algorithm-b');
    expect(audioFile.fingerprintVersion, '2');
    expect(audioFile.fingerprintedAt, 6000);
  });

  test('clears all fingerprint fields together', () async {
    await createAudioFile();

    await database.audioFilesDao.setFingerprint(
      audioFileId: 'audio-file-1',
      fingerprintValue: 'fingerprint-data',
      fingerprintAlgorithm: 'chromaprint',
      fingerprintVersion: '1',
      fingerprintedAt: 5000,
    );

    final updatedRows = await database.audioFilesDao.clearFingerprint(
      'audio-file-1',
    );

    final audioFile = await database.audioFilesDao.getById('audio-file-1');

    expect(updatedRows, 1);
    expect(audioFile!.fingerprintValue, isNull);
    expect(audioFile.fingerprintAlgorithm, isNull);
    expect(audioFile.fingerprintVersion, isNull);
    expect(audioFile.fingerprintedAt, isNull);
  });

  test('fingerprint operations return zero for a missing Audio File', () async {
    final setResult = await database.audioFilesDao.setFingerprint(
      audioFileId: 'missing-audio-file',
      fingerprintValue: 'fingerprint-data',
      fingerprintAlgorithm: 'chromaprint',
      fingerprintVersion: '1',
      fingerprintedAt: 5000,
    );

    final clearResult = await database.audioFilesDao.clearFingerprint(
      'missing-audio-file',
    );

    expect(setResult, 0);
    expect(clearResult, 0);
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

  test('deletes an Audio File Object', () async {
    await createAudioFile();

    final deletedRows = await database.audioFilesDao.deleteAudioFile(
      'audio-file-1',
    );

    final audioFile = await database.audioFilesDao.getById('audio-file-1');

    expect(deletedRows, 1);
    expect(audioFile, isNull);
  });

  test('keeps the Track after deleting its Audio File Object', () async {
    await createTrack();
    await createAudioFile(trackId: 'track-1');

    final deletedRows = await database.audioFilesDao.deleteAudioFile(
      'audio-file-1',
    );

    final audioFile = await database.audioFilesDao.getById('audio-file-1');
    final track = await database.tracksDao.getById('track-1');

    expect(deletedRows, 1);
    expect(audioFile, isNull);
    expect(track, isNotNull);
  });

  test('returns zero when deleting a missing Audio File Object', () async {
    final deletedRows = await database.audioFilesDao.deleteAudioFile(
      'missing-audio-file',
    );

    expect(deletedRows, 0);
  });
  test('prevents deleting an Audio File Object with a preference', () async {
    await createTrack();
    await createAudioFile(trackId: 'track-1');

    await database.trackAudioFilePreferencesDao.setPreference(
      trackId: 'track-1',
      audioFileId: 'audio-file-1',
      selectedAt: 3000,
    );

    await expectLater(
      database.audioFilesDao.deleteAudioFile('audio-file-1'),
      throwsA(anything),
    );

    final audioFile = await database.audioFilesDao.getById('audio-file-1');

    expect(audioFile, isNotNull);
  });

  test('deletes an Audio File Object after removing its preference', () async {
    await createTrack();
    await createAudioFile(trackId: 'track-1');

    await database.trackAudioFilePreferencesDao.setPreference(
      trackId: 'track-1',
      audioFileId: 'audio-file-1',
      selectedAt: 3000,
    );

    final removedPreferences = await database.trackAudioFilePreferencesDao
        .deleteByAudioFileId('audio-file-1');

    final deletedRows = await database.audioFilesDao.deleteAudioFile(
      'audio-file-1',
    );

    final track = await database.tracksDao.getById('track-1');

    expect(removedPreferences, 1);
    expect(deletedRows, 1);
    expect(track, isNotNull);
  });
  test(
    'prevents deleting an Audio File Object referenced by Playback Queue',
    () async {
      await createTrack();
      await createAudioFile(trackId: 'track-1');

      await database.playbackQueueDao.addItem(
        queueItemId: 'queue-item-1',
        trackId: 'track-1',
        preferredAudioFileId: 'audio-file-1',
        addedAt: 3000,
      );

      await expectLater(
        database.audioFilesDao.deleteAudioFile('audio-file-1'),
        throwsA(anything),
      );

      final audioFile = await database.audioFilesDao.getById('audio-file-1');
      final queueItems = await database.playbackQueueDao.getItems();

      expect(audioFile, isNotNull);
      expect(queueItems, hasLength(1));
      expect(queueItems.single.preferredAudioFileId, 'audio-file-1');
    },
  );
  test(
    'prevents deleting an Audio File Object used as embedded metadata source',
    () async {
      await createTrack();
      await createAudioFile(trackId: 'track-1');

      await database.trackMetadataDao.applyEmbeddedMetadata(
        trackId: 'track-1',
        sourceAudioFileId: 'audio-file-1',
        updatedAt: 3000,
        title: 'Embedded Title',
      );

      await expectLater(
        database.audioFilesDao.deleteAudioFile('audio-file-1'),
        throwsA(anything),
      );

      final audioFile = await database.audioFilesDao.getById('audio-file-1');
      final metadata = await database.trackMetadataDao.getByTrackId('track-1');

      expect(audioFile, isNotNull);
      expect(metadata, isNotNull);
      expect(metadata!.title, 'Embedded Title');
      expect(metadata.titleSourceAudioFileId, 'audio-file-1');
    },
  );
  test('cascades deletion to Audio File metadata', () async {
    await createAudioFile();

    await database.audioFileMetadataDao.upsertMetadata(
      audioFileId: 'audio-file-1',
      readAt: 3000,
      title: 'Test Title',
      artist: 'Test Artist',
      album: 'Test Album',
    );

    final metadataBefore = await database.audioFileMetadataDao.getByAudioFileId(
      'audio-file-1',
    );

    expect(metadataBefore, isNotNull);

    final deletedRows = await database.audioFilesDao.deleteAudioFile(
      'audio-file-1',
    );

    final metadataAfter = await database.audioFileMetadataDao.getByAudioFileId(
      'audio-file-1',
    );

    expect(deletedRows, 1);
    expect(metadataAfter, isNull);
  });

  test('cascades deletion to Audio File usage statistics', () async {
    await createAudioFile();

    await database.audioFileUsageStatsDao.recordPlayback(
      audioFileId: 'audio-file-1',
      playedDurationMs: 120000,
      playedAt: 3000,
    );

    final statsBefore = await database.audioFileUsageStatsDao.getByAudioFileId(
      'audio-file-1',
    );

    expect(statsBefore, isNotNull);
    expect(statsBefore!.playCount, 1);

    final deletedRows = await database.audioFilesDao.deleteAudioFile(
      'audio-file-1',
    );

    final statsAfter = await database.audioFileUsageStatsDao.getByAudioFileId(
      'audio-file-1',
    );

    expect(deletedRows, 1);
    expect(statsAfter, isNull);
  });
}
