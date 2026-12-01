import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_playback_state_dao_test_',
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

  Future<void> createTrack(String trackId) async {
    await database.tracksDao.createTrack(trackId: trackId, createdAt: 1000);
  }

  Future<void> createAudioFile({
    required String audioFileId,
    required String trackId,
  }) async {
    await database.audioFilesDao.createAudioFile(
      audioFileId: audioFileId,
      trackId: trackId,
      createdAt: 1000,
      updatedAt: 1000,
    );
  }

  test('returns null when no playback state exists', () async {
    final state = await database.playbackStateDao.getState();

    expect(state, isNull);
  });

  test('saves playback state without a selected Track', () async {
    final affectedRows = await database.playbackStateDao.saveState(
      currentTrackId: null,
      currentAudioFileId: null,
      positionMs: 0,
      volume: 1.0,
      repeatMode: 'off',
      shuffleEnabled: false,
      wasPlaying: false,
      updatedAt: 1000,
    );

    final state = await database.playbackStateDao.getState();

    expect(affectedRows, 1);
    expect(state, isNotNull);
    expect(state!.stateId, 1);
    expect(state.currentTrackId, isNull);
    expect(state.currentAudioFileId, isNull);
    expect(state.positionMs, 0);
    expect(state.volume, 1.0);
    expect(state.repeatMode, 'off');
    expect(state.shuffleEnabled, 0);
    expect(state.wasPlaying, 0);
    expect(state.updatedAt, 1000);
  });

  test('saves a selected Track without an Audio File', () async {
    await createTrack('track-1');

    await database.playbackStateDao.saveState(
      currentTrackId: 'track-1',
      currentAudioFileId: null,
      positionMs: 15000,
      volume: 0.75,
      repeatMode: 'one',
      shuffleEnabled: true,
      wasPlaying: true,
      updatedAt: 2000,
    );

    final state = await database.playbackStateDao.getState();

    expect(state, isNotNull);
    expect(state!.currentTrackId, 'track-1');
    expect(state.currentAudioFileId, isNull);
    expect(state.positionMs, 15000);
    expect(state.volume, 0.75);
    expect(state.repeatMode, 'one');
    expect(state.shuffleEnabled, 1);
    expect(state.wasPlaying, 1);
  });

  test('saves a Track with its associated Audio File', () async {
    await createTrack('track-1');
    await createAudioFile(audioFileId: 'audio-1', trackId: 'track-1');

    await database.playbackStateDao.saveState(
      currentTrackId: 'track-1',
      currentAudioFileId: 'audio-1',
      positionMs: 30000,
      volume: 0.5,
      repeatMode: 'all',
      shuffleEnabled: false,
      wasPlaying: true,
      updatedAt: 3000,
    );

    final state = await database.playbackStateDao.getState();

    expect(state, isNotNull);
    expect(state!.currentTrackId, 'track-1');
    expect(state.currentAudioFileId, 'audio-1');
    expect(state.positionMs, 30000);
    expect(state.volume, 0.5);
    expect(state.repeatMode, 'all');
    expect(state.shuffleEnabled, 0);
    expect(state.wasPlaying, 1);
  });

  test('rejects an Audio File without a Track', () async {
    await expectLater(
      database.playbackStateDao.saveState(
        currentTrackId: null,
        currentAudioFileId: 'audio-1',
        positionMs: 0,
        volume: 1.0,
        repeatMode: 'off',
        shuffleEnabled: false,
        wasPlaying: false,
        updatedAt: 1000,
      ),
      throwsA(isA<Exception>()),
    );

    expect(await database.playbackStateDao.getState(), isNull);
  });

  test('rejects an Audio File belonging to another Track', () async {
    await createTrack('track-1');
    await createTrack('track-2');
    await createAudioFile(audioFileId: 'audio-1', trackId: 'track-1');

    await expectLater(
      database.playbackStateDao.saveState(
        currentTrackId: 'track-2',
        currentAudioFileId: 'audio-1',
        positionMs: 0,
        volume: 1.0,
        repeatMode: 'off',
        shuffleEnabled: false,
        wasPlaying: false,
        updatedAt: 1000,
      ),
      throwsA(isA<Exception>()),
    );

    expect(await database.playbackStateDao.getState(), isNull);
  });

  test(
    'updates the existing singleton state instead of inserting another',
    () async {
      await database.playbackStateDao.saveState(
        currentTrackId: null,
        currentAudioFileId: null,
        positionMs: 1000,
        volume: 1.0,
        repeatMode: 'off',
        shuffleEnabled: false,
        wasPlaying: false,
        updatedAt: 1000,
      );

      await database.playbackStateDao.saveState(
        currentTrackId: null,
        currentAudioFileId: null,
        positionMs: 5000,
        volume: 0.8,
        repeatMode: 'all',
        shuffleEnabled: true,
        wasPlaying: true,
        updatedAt: 2000,
      );

      final rows = await database.select(database.playbackState).get();
      final state = await database.playbackStateDao.getState();

      expect(rows, hasLength(1));
      expect(state, isNotNull);
      expect(state!.positionMs, 5000);
      expect(state.volume, 0.8);
      expect(state.repeatMode, 'all');
      expect(state.shuffleEnabled, 1);
      expect(state.wasPlaying, 1);
      expect(state.updatedAt, 2000);
    },
  );

  test('clears the saved playback state', () async {
    await database.playbackStateDao.saveState(
      currentTrackId: null,
      currentAudioFileId: null,
      positionMs: 1000,
      volume: 1.0,
      repeatMode: 'off',
      shuffleEnabled: false,
      wasPlaying: false,
      updatedAt: 1000,
    );

    final deletedCount = await database.playbackStateDao.clearState();
    final state = await database.playbackStateDao.getState();

    expect(deletedCount, 1);
    expect(state, isNull);
  });

  test('returns zero when clearing a non-existing state', () async {
    final deletedCount = await database.playbackStateDao.clearState();

    expect(deletedCount, 0);
  });

  test('rejects a negative position', () async {
    await expectLater(
      database.playbackStateDao.saveState(
        currentTrackId: null,
        currentAudioFileId: null,
        positionMs: -1,
        volume: 1.0,
        repeatMode: 'off',
        shuffleEnabled: false,
        wasPlaying: false,
        updatedAt: 1000,
      ),
      throwsArgumentError,
    );

    expect(await database.playbackStateDao.getState(), isNull);
  });

  test('rejects volume outside the allowed range', () async {
    for (final volume in [-0.1, 1.1, double.nan, double.infinity]) {
      await expectLater(
        database.playbackStateDao.saveState(
          currentTrackId: null,
          currentAudioFileId: null,
          positionMs: 0,
          volume: volume,
          repeatMode: 'off',
          shuffleEnabled: false,
          wasPlaying: false,
          updatedAt: 1000,
        ),
        throwsArgumentError,
      );
    }

    expect(await database.playbackStateDao.getState(), isNull);
  });

  test('rejects an unsupported repeat mode', () async {
    await expectLater(
      database.playbackStateDao.saveState(
        currentTrackId: null,
        currentAudioFileId: null,
        positionMs: 0,
        volume: 1.0,
        repeatMode: 'invalid',
        shuffleEnabled: false,
        wasPlaying: false,
        updatedAt: 1000,
      ),
      throwsArgumentError,
    );

    expect(await database.playbackStateDao.getState(), isNull);
  });

  test('deleting an Audio File preserves its selected Track', () async {
    await createTrack('track-1');
    await createAudioFile(audioFileId: 'audio-1', trackId: 'track-1');

    await database.playbackStateDao.saveState(
      currentTrackId: 'track-1',
      currentAudioFileId: 'audio-1',
      positionMs: 30000,
      volume: 0.5,
      repeatMode: 'all',
      shuffleEnabled: false,
      wasPlaying: true,
      updatedAt: 3000,
    );

    await database.customStatement(
      'DELETE FROM audio_files WHERE audio_file_id = ?',
      ['audio-1'],
    );

    final state = await database.playbackStateDao.getState();

    expect(state, isNotNull);
    expect(state!.currentTrackId, 'track-1');
    expect(state.currentAudioFileId, isNull);
    expect(state.positionMs, 30000);
    expect(state.volume, 0.5);
    expect(state.repeatMode, 'all');
    expect(state.shuffleEnabled, 0);
    expect(state.wasPlaying, 1);
    expect(state.updatedAt, 3000);
  });

  test('deleting a Track clears its saved playback selection', () async {
    await createTrack('track-1');
    await createAudioFile(audioFileId: 'audio-1', trackId: 'track-1');

    await database.playbackStateDao.saveState(
      currentTrackId: 'track-1',
      currentAudioFileId: 'audio-1',
      positionMs: 30000,
      volume: 0.5,
      repeatMode: 'all',
      shuffleEnabled: false,
      wasPlaying: true,
      updatedAt: 3000,
    );

    await database.customStatement(
      'DELETE FROM audio_files WHERE audio_file_id = ?',
      ['audio-1'],
    );

    await database.customStatement('DELETE FROM tracks WHERE track_id = ?', [
      'track-1',
    ]);

    final state = await database.playbackStateDao.getState();

    expect(state, isNotNull);
    expect(state!.currentTrackId, isNull);
    expect(state.currentAudioFileId, isNull);
    expect(state.positionMs, 30000);
    expect(state.volume, 0.5);
    expect(state.repeatMode, 'all');
    expect(state.shuffleEnabled, 0);
    expect(state.wasPlaying, 1);
    expect(state.updatedAt, 3000);
  });
}
