import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_track_audio_file_preferences_dao_test_',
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
  }) {
    return database.audioFilesDao.createAudioFile(
      audioFileId: audioFileId,
      trackId: trackId,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
  }

  Future<int> setPreference({
    String trackId = 'track-1',
    String audioFileId = 'audio-file-1',
    int selectedAt = 3000,
  }) {
    return database.trackAudioFilePreferencesDao.setPreference(
      trackId: trackId,
      audioFileId: audioFileId,
      selectedAt: selectedAt,
    );
  }

  test('saves and retrieves a preferred Audio File for a Track', () async {
    await createTrack();
    await createAudioFile(trackId: 'track-1');

    final insertedCount = await setPreference(selectedAt: 4000);

    expect(insertedCount, 1);

    final preference = await database.trackAudioFilePreferencesDao.getByTrackId(
      'track-1',
    );

    expect(preference, isNotNull);
    expect(preference!.trackId, 'track-1');
    expect(preference.audioFileId, 'audio-file-1');
    expect(preference.selectedAt, 4000);
  });

  test('returns null when no preference exists', () async {
    expect(
      await database.trackAudioFilePreferencesDao.getByTrackId('track-1'),
      isNull,
    );
    expect(
      await database.trackAudioFilePreferencesDao.getByAudioFileId(
        'audio-file-1',
      ),
      isNull,
    );
  });

  test('finds a preference by Audio File ID', () async {
    await createTrack();
    await createAudioFile(trackId: 'track-1');
    await setPreference();

    final preference = await database.trackAudioFilePreferencesDao
        .getByAudioFileId('audio-file-1');

    expect(preference, isNotNull);
    expect(preference!.trackId, 'track-1');
    expect(preference.audioFileId, 'audio-file-1');
  });

  test('replaces the existing preference for a Track', () async {
    await createTrack();
    await createAudioFile(audioFileId: 'audio-file-1', trackId: 'track-1');
    await createAudioFile(
      audioFileId: 'audio-file-2',
      trackId: 'track-1',
      createdAt: 3000,
    );

    await setPreference(audioFileId: 'audio-file-1', selectedAt: 4000);

    final updatedCount = await setPreference(
      audioFileId: 'audio-file-2',
      selectedAt: 5000,
    );

    expect(updatedCount, 1);

    final preference = await database.trackAudioFilePreferencesDao.getByTrackId(
      'track-1',
    );

    expect(preference, isNotNull);
    expect(preference!.audioFileId, 'audio-file-2');
    expect(preference.selectedAt, 5000);

    final allPreferences = await database
        .select(database.trackAudioFilePreferences)
        .get();

    expect(allPreferences, hasLength(1));
  });

  test('rejects a preference for a missing Track', () async {
    await createAudioFile(trackId: null);

    await expectLater(
      setPreference(trackId: 'missing-track'),
      throwsA(anything),
    );
  });

  test('rejects a preference for a missing Audio File', () async {
    await createTrack();

    await expectLater(
      setPreference(audioFileId: 'missing-audio-file'),
      throwsA(anything),
    );
  });

  test('rejects an Audio File belonging to another Track', () async {
    await createTrack(trackId: 'track-1');
    await createTrack(trackId: 'track-2');
    await createAudioFile(audioFileId: 'audio-file-1', trackId: 'track-1');

    await expectLater(
      setPreference(trackId: 'track-2', audioFileId: 'audio-file-1'),
      throwsA(anything),
    );

    expect(
      await database.trackAudioFilePreferencesDao.getByTrackId('track-2'),
      isNull,
    );
  });

  test(
    'deletes a preference by Track ID without deleting its entities',
    () async {
      await createTrack();
      await createAudioFile(trackId: 'track-1');
      await setPreference();

      final deletedCount = await database.trackAudioFilePreferencesDao
          .deleteByTrackId('track-1');

      expect(deletedCount, 1);
      expect(
        await database.trackAudioFilePreferencesDao.getByTrackId('track-1'),
        isNull,
      );
      expect(await database.tracksDao.getById('track-1'), isNotNull);
      expect(await database.audioFilesDao.getById('audio-file-1'), isNotNull);
    },
  );

  test('deletes a preference by Audio File ID', () async {
    await createTrack();
    await createAudioFile(trackId: 'track-1');
    await setPreference();

    final deletedCount = await database.trackAudioFilePreferencesDao
        .deleteByAudioFileId('audio-file-1');

    expect(deletedCount, 1);
    expect(
      await database.trackAudioFilePreferencesDao.getByTrackId('track-1'),
      isNull,
    );
  });

  test('deleting a missing preference returns zero', () async {
    expect(
      await database.trackAudioFilePreferencesDao.deleteByTrackId(
        'missing-track',
      ),
      0,
    );
    expect(
      await database.trackAudioFilePreferencesDao.deleteByAudioFileId(
        'missing-audio-file',
      ),
      0,
    );
  });

  test('database prevents deleting an Audio File with a preference', () async {
    await createTrack();
    await createAudioFile(trackId: 'track-1');
    await setPreference();

    await expectLater(
      database.customStatement(
        "DELETE FROM audio_files WHERE audio_file_id = 'audio-file-1'",
      ),
      throwsA(anything),
    );

    expect(await database.audioFilesDao.getById('audio-file-1'), isNotNull);
    expect(
      await database.trackAudioFilePreferencesDao.getByTrackId('track-1'),
      isNotNull,
    );
  });
}
