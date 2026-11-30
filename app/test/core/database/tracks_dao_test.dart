import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_tracks_dao_test_',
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

  Future<void> createTrack({
    String trackId = 'track-1',
    int createdAt = 1000,
  }) async {
    await database.tracksDao.createTrack(
      trackId: trackId,
      createdAt: createdAt,
    );
  }

  test('creates and retrieves a Track', () async {
    await createTrack();

    final track = await database.tracksDao.getById('track-1');

    expect(track, isNotNull);
    expect(track!.trackId, 'track-1');
    expect(track.createdAt, 1000);
    expect(track.updatedAt, 1000);
    expect(track.recordStatus, 'active');
  });

  test('returns null when Track does not exist', () async {
    final track = await database.tracksDao.getById('missing-track');

    expect(track, isNull);
  });

  test('returns Tracks matching multiple IDs', () async {
    await createTrack(trackId: 'track-1', createdAt: 1000);

    await createTrack(trackId: 'track-2', createdAt: 2000);

    await createTrack(trackId: 'track-3', createdAt: 3000);

    final tracks = await database.tracksDao.getByIds(['track-3', 'track-1']);

    expect(tracks, hasLength(2));
    expect(tracks.map((track) => track.trackId).toList(), [
      'track-1',
      'track-3',
    ]);
  });

  test('returns an empty list for an empty ID collection', () async {
    await createTrack();

    final tracks = await database.tracksDao.getByIds([]);

    expect(tracks, isEmpty);
  });

  test('returns Tracks by record status', () async {
    await createTrack(trackId: 'track-1');
    await createTrack(trackId: 'track-2', createdAt: 2000);

    await database.tracksDao.updateRecordStatus(
      trackId: 'track-2',
      status: 'archived',
      updatedAt: 3000,
    );

    final activeTracks = await database.tracksDao.getByStatus('active');

    final archivedTracks = await database.tracksDao.getByStatus('archived');

    expect(activeTracks, hasLength(1));
    expect(activeTracks.single.trackId, 'track-1');

    expect(archivedTracks, hasLength(1));
    expect(archivedTracks.single.trackId, 'track-2');
  });

  test('updates Track status and timestamp', () async {
    await createTrack();

    final updated = await database.tracksDao.updateRecordStatus(
      trackId: 'track-1',
      status: 'archived',
      updatedAt: 5000,
    );

    final track = await database.tracksDao.getById('track-1');

    expect(updated, 1);
    expect(track, isNotNull);
    expect(track!.recordStatus, 'archived');
    expect(track.updatedAt, 5000);
    expect(track.createdAt, 1000);
  });

  test('does not allow setting merged status directly', () async {
    await createTrack();

    expect(
      () => database.tracksDao.updateRecordStatus(
        trackId: 'track-1',
        status: 'merged',
        updatedAt: 5000,
      ),
      throwsArgumentError,
    );

    final track = await database.tracksDao.getById('track-1');

    expect(track!.recordStatus, 'active');
    expect(track.updatedAt, 1000);
  });

  test('does not update a Track that does not exist', () async {
    final updated = await database.tracksDao.updateRecordStatus(
      trackId: 'missing-track',
      status: 'archived',
      updatedAt: 5000,
    );

    expect(updated, 0);
  });

  test('counts all Tracks and Tracks by status', () async {
    await createTrack(trackId: 'track-1');
    await createTrack(trackId: 'track-2', createdAt: 2000);
    await createTrack(trackId: 'track-3', createdAt: 3000);

    await database.tracksDao.updateRecordStatus(
      trackId: 'track-3',
      status: 'archived',
      updatedAt: 4000,
    );

    expect(await database.tracksDao.countAll(), 3);
    expect(await database.tracksDao.countByStatus('active'), 2);
    expect(await database.tracksDao.countByStatus('archived'), 1);
    expect(await database.tracksDao.countByStatus('merged'), 0);
  });

  test('rejects an unknown status in status queries', () async {
    expect(
      () => database.tracksDao.getByStatus('unknown'),
      throwsArgumentError,
    );

    expect(
      () => database.tracksDao.countByStatus('unknown'),
      throwsArgumentError,
    );
  });
}
