import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_audio_file_usage_stats_dao_test_',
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

  Future<void> createAudioFile({String audioFileId = 'audio-file-1'}) {
    return database.audioFilesDao.createAudioFile(
      audioFileId: audioFileId,
      createdAt: 1000,
      updatedAt: 1000,
    );
  }

  test('records the first playback session', () async {
    await createAudioFile();

    final affectedRows = await database.audioFileUsageStatsDao.recordPlayback(
      audioFileId: 'audio-file-1',
      playedDurationMs: 12000,
      playedAt: 2000,
    );

    final stats = await database.audioFileUsageStatsDao.getByAudioFileId(
      'audio-file-1',
    );

    expect(affectedRows, 1);
    expect(stats, isNotNull);
    expect(stats!.audioFileId, 'audio-file-1');
    expect(stats.playCount, 1);
    expect(stats.totalPlayedMs, 12000);
    expect(stats.lastUsedAt, 2000);
    expect(stats.updatedAt, 2000);
  });

  test('accumulates playback sessions atomically', () async {
    await createAudioFile();

    await database.audioFileUsageStatsDao.recordPlayback(
      audioFileId: 'audio-file-1',
      playedDurationMs: 12000,
      playedAt: 2000,
    );

    await database.audioFileUsageStatsDao.recordPlayback(
      audioFileId: 'audio-file-1',
      playedDurationMs: 8000,
      playedAt: 3000,
    );

    final stats = await database.audioFileUsageStatsDao.getByAudioFileId(
      'audio-file-1',
    );

    expect(stats, isNotNull);
    expect(stats!.playCount, 2);
    expect(stats.totalPlayedMs, 20000);
    expect(stats.lastUsedAt, 3000);
    expect(stats.updatedAt, 3000);
  });

  test(
    'counts a zero-duration session without increasing total time',
    () async {
      await createAudioFile();

      await database.audioFileUsageStatsDao.recordPlayback(
        audioFileId: 'audio-file-1',
        playedDurationMs: 0,
        playedAt: 2000,
      );

      final stats = await database.audioFileUsageStatsDao.getByAudioFileId(
        'audio-file-1',
      );

      expect(stats, isNotNull);
      expect(stats!.playCount, 1);
      expect(stats.totalPlayedMs, 0);
    },
  );

  test('returns null when usage statistics do not exist', () async {
    await createAudioFile();

    final stats = await database.audioFileUsageStatsDao.getByAudioFileId(
      'audio-file-1',
    );

    expect(stats, isNull);
  });

  test(
    'deletes usage statistics without deleting the Audio File Object',
    () async {
      await createAudioFile();

      await database.audioFileUsageStatsDao.recordPlayback(
        audioFileId: 'audio-file-1',
        playedDurationMs: 12000,
        playedAt: 2000,
      );

      final deletedCount = await database.audioFileUsageStatsDao
          .deleteByAudioFileId('audio-file-1');

      final stats = await database.audioFileUsageStatsDao.getByAudioFileId(
        'audio-file-1',
      );
      final audioFile = await database.audioFilesDao.getById('audio-file-1');

      expect(deletedCount, 1);
      expect(stats, isNull);
      expect(audioFile, isNotNull);
    },
  );

  test('returns zero when deleting non-existing usage statistics', () async {
    await createAudioFile();

    final deletedCount = await database.audioFileUsageStatsDao
        .deleteByAudioFileId('audio-file-1');

    expect(deletedCount, 0);
  });

  test('rejects a negative played duration', () async {
    await createAudioFile();

    await expectLater(
      database.audioFileUsageStatsDao.recordPlayback(
        audioFileId: 'audio-file-1',
        playedDurationMs: -1,
        playedAt: 2000,
      ),
      throwsArgumentError,
    );

    final stats = await database.audioFileUsageStatsDao.getByAudioFileId(
      'audio-file-1',
    );

    expect(stats, isNull);
  });

  test('rejects a reference to a non-existing Audio File Object', () async {
    await expectLater(
      database.audioFileUsageStatsDao.recordPlayback(
        audioFileId: 'missing-audio-file',
        playedDurationMs: 12000,
        playedAt: 2000,
      ),
      throwsA(anything),
    );
  });
}
