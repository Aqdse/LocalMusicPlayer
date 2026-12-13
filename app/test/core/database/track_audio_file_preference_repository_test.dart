import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/repositories/drift_track_audio_file_preference_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late DriftTrackAudioFilePreferenceRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_track_audio_file_preference_repository_test_',
    );
    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );
    await database.customSelect('SELECT 1').get();
    repository = DriftTrackAudioFilePreferenceRepository(
      database.trackAudioFilePreferencesDao,
    );
  });

  tearDown(() async {
    await database.close();
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<void> createTrack(String id) =>
      database.tracksDao.createTrack(trackId: id, createdAt: 1000);

  Future<void> createAudioFile(String id, String trackId) =>
      database.audioFilesDao.createAudioFile(
        audioFileId: id,
        trackId: trackId,
        createdAt: 1000,
        updatedAt: 1000,
      );

  test('returns null when no preference exists', () async {
    expect(await repository.getByTrackId('track-1'), isNull);
  });

  test('stores and retrieves a preferred Audio File', () async {
    await createTrack('track-1');
    await createAudioFile('audio-1', 'track-1');

    expect(
      await repository.setPreference(
        trackId: 'track-1',
        audioFileId: 'audio-1',
        selectedAt: 2000,
      ),
      isTrue,
    );

    final preference = await repository.getByTrackId('track-1');
    expect(preference, isNotNull);
    expect(preference!.trackId, 'track-1');
    expect(preference.audioFileId, 'audio-1');
    expect(preference.selectedAt, 2000);
  });

  test('replaces an existing preference', () async {
    await createTrack('track-1');
    await createAudioFile('audio-1', 'track-1');
    await createAudioFile('audio-2', 'track-1');

    await repository.setPreference(
      trackId: 'track-1',
      audioFileId: 'audio-1',
      selectedAt: 2000,
    );
    await repository.setPreference(
      trackId: 'track-1',
      audioFileId: 'audio-2',
      selectedAt: 3000,
    );

    final preference = await repository.getByTrackId('track-1');
    expect(preference!.audioFileId, 'audio-2');
    expect(preference.selectedAt, 3000);
  });

  test('database rejects preference for Audio File owned by another Track', () async {
    await createTrack('track-1');
    await createTrack('track-2');
    await createAudioFile('audio-1', 'track-1');

    await expectLater(
      repository.setPreference(
        trackId: 'track-2',
        audioFileId: 'audio-1',
        selectedAt: 2000,
      ),
      throwsA(anything),
    );
    expect(await repository.getByTrackId('track-2'), isNull);
  });

  test('clears preference by Track ID without deleting either entity', () async {
    await createTrack('track-1');
    await createAudioFile('audio-1', 'track-1');
    await repository.setPreference(
      trackId: 'track-1',
      audioFileId: 'audio-1',
      selectedAt: 2000,
    );

    expect(await repository.clearPreference('track-1'), isTrue);
    expect(await repository.getByTrackId('track-1'), isNull);
    expect(await database.tracksDao.getById('track-1'), isNotNull);
    expect(await database.audioFilesDao.getById('audio-1'), isNotNull);
    expect(await repository.clearPreference('track-1'), isFalse);
  });

  test('clears preference by Audio File ID', () async {
    await createTrack('track-1');
    await createAudioFile('audio-1', 'track-1');
    await repository.setPreference(
      trackId: 'track-1',
      audioFileId: 'audio-1',
      selectedAt: 2000,
    );

    expect(await repository.clearPreferenceForAudioFile('audio-1'), isTrue);
    expect(await repository.getByTrackId('track-1'), isNull);
  });
}
