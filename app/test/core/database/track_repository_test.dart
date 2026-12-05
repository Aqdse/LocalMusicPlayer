import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/track_repository.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/models/track_record.dart';
import 'package:local_music_player/core/database/repositories/drift_track_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late TrackRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_track_repository_test_',
    );

    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );

    await database.customSelect('SELECT 1').get();

    repository = DriftTrackRepository(database.tracksDao);
  });

  tearDown(() async {
    await database.close();

    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<void> createTrack({String trackId = 'track-1', int createdAt = 1000}) {
    return repository.createTrack(trackId: trackId, createdAt: createdAt);
  }

  test('creates and retrieves a Track without exposing Drift types', () async {
    await createTrack();

    final track = await repository.getById('track-1');

    expect(track, isNotNull);
    expect(track!.trackId, 'track-1');
    expect(track.createdAt, 1000);
    expect(track.updatedAt, 1000);
    expect(track.status, TrackRecordStatus.active);
  });

  test('returns null when Track does not exist', () async {
    final track = await repository.getById('missing-track');

    expect(track, isNull);
  });

  test('returns Tracks matching IDs in stable order', () async {
    await createTrack(trackId: 'track-1', createdAt: 1000);
    await createTrack(trackId: 'track-2', createdAt: 2000);
    await createTrack(trackId: 'track-3', createdAt: 3000);

    final tracks = await repository.getByIds(['track-3', 'track-1']);

    expect(tracks.map((track) => track.trackId).toList(), [
      'track-1',
      'track-3',
    ]);
  });

  test('returns an empty list for an empty ID collection', () async {
    await createTrack();

    final tracks = await repository.getByIds([]);

    expect(tracks, isEmpty);
  });

  test('returns Tracks by status', () async {
    await createTrack(trackId: 'track-1');
    await createTrack(trackId: 'track-2', createdAt: 2000);

    await repository.updateStatus(
      trackId: 'track-2',
      status: TrackRecordStatus.archived,
      updatedAt: 3000,
    );

    final activeTracks = await repository.getByStatus(TrackRecordStatus.active);
    final archivedTracks = await repository.getByStatus(
      TrackRecordStatus.archived,
    );

    expect(activeTracks.map((track) => track.trackId), ['track-1']);
    expect(archivedTracks.map((track) => track.trackId), ['track-2']);
  });

  test('updates status and timestamp', () async {
    await createTrack();

    final updated = await repository.updateStatus(
      trackId: 'track-1',
      status: TrackRecordStatus.archived,
      updatedAt: 5000,
    );

    final track = await repository.getById('track-1');

    expect(updated, isTrue);
    expect(track!.status, TrackRecordStatus.archived);
    expect(track.updatedAt, 5000);
    expect(track.createdAt, 1000);
  });

  test('does not allow assigning merged status directly', () async {
    await createTrack();

    await expectLater(
      repository.updateStatus(
        trackId: 'track-1',
        status: TrackRecordStatus.merged,
        updatedAt: 5000,
      ),
      throwsArgumentError,
    );

    final track = await repository.getById('track-1');

    expect(track!.status, TrackRecordStatus.active);
    expect(track.updatedAt, 1000);
  });

  test('returns false when updating a missing Track', () async {
    final updated = await repository.updateStatus(
      trackId: 'missing-track',
      status: TrackRecordStatus.archived,
      updatedAt: 5000,
    );

    expect(updated, isFalse);
  });

  test('counts all Tracks and Tracks by status', () async {
    await createTrack(trackId: 'track-1');
    await createTrack(trackId: 'track-2', createdAt: 2000);
    await createTrack(trackId: 'track-3', createdAt: 3000);

    await repository.updateStatus(
      trackId: 'track-3',
      status: TrackRecordStatus.archived,
      updatedAt: 4000,
    );

    expect(await repository.countAll(), 3);
    expect(await repository.countByStatus(TrackRecordStatus.active), 2);
    expect(await repository.countByStatus(TrackRecordStatus.archived), 1);
    expect(await repository.countByStatus(TrackRecordStatus.merged), 0);
  });
}
