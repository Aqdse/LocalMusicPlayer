import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_audio_file_deletion_integrity_test_',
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

  Future<void> createTrackAndAudioFile() async {
    await database.tracksDao.createTrack(trackId: 'track-1', createdAt: 1000);

    await database.audioFilesDao.createAudioFile(
      audioFileId: 'audio-file-1',
      trackId: 'track-1',
      createdAt: 2000,
      updatedAt: 2000,
    );
  }

  test(
    'deleting an Audio File clears playback selection but preserves Track',
    () async {
      await createTrackAndAudioFile();

      await database.playbackStateDao.saveState(
        currentTrackId: 'track-1',
        currentAudioFileId: 'audio-file-1',
        positionMs: 30000,
        volume: 0.5,
        repeatMode: 'all',
        shuffleEnabled: false,
        wasPlaying: true,
        updatedAt: 3000,
      );

      final deletedRows = await database.audioFilesDao.deleteAudioFile(
        'audio-file-1',
      );

      final state = await database.playbackStateDao.getState();
      final track = await database.tracksDao.getById('track-1');
      final audioFile = await database.audioFilesDao.getById('audio-file-1');

      expect(deletedRows, 1);
      expect(track, isNotNull);
      expect(audioFile, isNull);

      expect(state, isNotNull);
      expect(state!.currentTrackId, 'track-1');
      expect(state.currentAudioFileId, isNull);
      expect(state.positionMs, 30000);
      expect(state.volume, 0.5);
      expect(state.repeatMode, 'all');
      expect(state.shuffleEnabled, 0);
      expect(state.wasPlaying, 1);
      expect(state.updatedAt, 3000);
    },
  );

  test(
    'prevents deleting an Audio File used as embedded Track Artist source',
    () async {
      await createTrackAndAudioFile();

      await database.customStatement(
        '''
        INSERT INTO artists (
          artist_id,
          name,
          normalized_name,
          created_at,
          updated_at
        )
        VALUES (?, ?, ?, ?, ?)
        ''',
        ['artist-1', 'Test Artist', 'test artist', 1000, 1000],
      );

      await database.customStatement(
        '''
        INSERT INTO track_artists (
          track_id,
          artist_id,
          role,
          position,
          origin,
          source_audio_file_id
        )
        VALUES (?, ?, ?, ?, ?, ?)
        ''',
        ['track-1', 'artist-1', 'primary', 0, 'embedded', 'audio-file-1'],
      );

      await expectLater(
        database.audioFilesDao.deleteAudioFile('audio-file-1'),
        throwsA(anything),
      );

      final audioFile = await database.audioFilesDao.getById('audio-file-1');
      final artistLinks = await database
          .customSelect('SELECT * FROM track_artists')
          .get();

      expect(audioFile, isNotNull);
      expect(artistLinks, hasLength(1));
    },
  );

  test(
    'prevents deleting an Audio File used as embedded Track Album source',
    () async {
      await createTrackAndAudioFile();

      await database.customStatement(
        '''
        INSERT INTO albums (
          album_id,
          title,
          normalized_title,
          created_at,
          updated_at
        )
        VALUES (?, ?, ?, ?, ?)
        ''',
        ['album-1', 'Test Album', 'test album', 1000, 1000],
      );

      await database.customStatement(
        '''
        INSERT INTO track_albums (
          track_album_id,
          track_id,
          album_id,
          origin,
          source_audio_file_id
        )
        VALUES (?, ?, ?, ?, ?)
        ''',
        ['track-album-1', 'track-1', 'album-1', 'embedded', 'audio-file-1'],
      );

      await expectLater(
        database.audioFilesDao.deleteAudioFile('audio-file-1'),
        throwsA(anything),
      );

      final audioFile = await database.audioFilesDao.getById('audio-file-1');
      final albumLinks = await database
          .customSelect('SELECT * FROM track_albums')
          .get();

      expect(audioFile, isNotNull);
      expect(albumLinks, hasLength(1));
    },
  );
}
