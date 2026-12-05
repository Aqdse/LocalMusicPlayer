import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/track_repository.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/models/track_query.dart';
import 'package:local_music_player/core/database/models/track_record.dart';
import 'package:local_music_player/core/database/repositories/drift_track_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late TrackRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_track_library_query_test_',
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

  Future<void> createTrack({
    required String trackId,
    required String title,
    int? year,
    int createdAt = 1000,
  }) async {
    await repository.createTrack(trackId: trackId, createdAt: createdAt);

    await database.trackMetadataDao.replaceUserMetadata(
      trackId: trackId,
      title: title,
      year: year,
      updatedAt: createdAt,
    );
  }

  test('returns an empty page for an empty library', () async {
    final page = await repository.getPage(const TrackQuery());

    expect(page.tracks, isEmpty);
    expect(page.totalCount, 0);
  });

  test('returns a page with total count and stable title ordering', () async {
    await createTrack(trackId: 'track-3', title: 'Charlie');
    await createTrack(trackId: 'track-1', title: 'Alpha');
    await createTrack(trackId: 'track-2', title: 'Bravo');

    final page = await repository.getPage(const TrackQuery());

    expect(page.totalCount, 3);
    expect(page.tracks.map((track) => track.trackId).toList(), [
      'track-1',
      'track-2',
      'track-3',
    ]);
  });

  test('applies page size and offset without changing total count', () async {
    await createTrack(trackId: 'track-1', title: 'Alpha');
    await createTrack(trackId: 'track-2', title: 'Bravo');
    await createTrack(trackId: 'track-3', title: 'Charlie');

    final page = await repository.getPage(
      const TrackQuery(pageSize: 2, offset: 1),
    );

    expect(page.totalCount, 3);
    expect(page.tracks.map((track) => track.trackId).toList(), [
      'track-2',
      'track-3',
    ]);
  });

  test('filters Tracks by search text', () async {
    await createTrack(trackId: 'track-1', title: 'Northern Lights');
    await createTrack(trackId: 'track-2', title: 'Summer Rain');
    await createTrack(trackId: 'track-3', title: 'Northern Road');

    final page = await repository.getPage(
      const TrackQuery(searchText: 'Northern'),
    );

    expect(page.totalCount, 2);
    expect(page.tracks.map((track) => track.trackId).toList(), [
      'track-1',
      'track-3',
    ]);
  });

  test('filters Tracks by user Tag', () async {
    await createTrack(trackId: 'track-1', title: 'Alpha');
    await createTrack(trackId: 'track-2', title: 'Bravo');

    await database.tagsDao.createTag(
      tagId: 'tag-favorite',
      name: 'Favorite',
      normalizedName: 'favorite',
      createdAt: 1000,
      updatedAt: 1000,
    );

    await database.tagsDao.addTagToTrack(
      trackId: 'track-2',
      tagId: 'tag-favorite',
      assignedAt: 2000,
    );

    final page = await repository.getPage(
      const TrackQuery(tagId: 'tag-favorite'),
    );

    expect(page.totalCount, 1);
    expect(page.tracks.single.trackId, 'track-2');
  });

  test('filters by Track status and can include archived Tracks', () async {
    await createTrack(trackId: 'track-1', title: 'Active');
    await createTrack(trackId: 'track-2', title: 'Archived');

    await repository.updateStatus(
      trackId: 'track-2',
      status: TrackRecordStatus.archived,
      updatedAt: 3000,
    );

    final activePage = await repository.getPage(const TrackQuery());

    final allPage = await repository.getPage(const TrackQuery(status: null));

    final archivedPage = await repository.getPage(
      const TrackQuery(status: TrackRecordStatus.archived),
    );

    expect(activePage.totalCount, 1);
    expect(activePage.tracks.single.trackId, 'track-1');

    expect(allPage.totalCount, 2);

    expect(archivedPage.totalCount, 1);
    expect(archivedPage.tracks.single.trackId, 'track-2');
  });

  test('sorts Tracks by year in descending order', () async {
    await createTrack(trackId: 'track-1', title: 'Alpha', year: 2020);
    await createTrack(trackId: 'track-2', title: 'Bravo', year: 2024);
    await createTrack(trackId: 'track-3', title: 'Charlie', year: 2022);

    final page = await repository.getPage(
      const TrackQuery(sortField: TrackSortField.year, descending: true),
    );

    expect(page.tracks.map((track) => track.trackId).toList(), [
      'track-2',
      'track-3',
      'track-1',
    ]);
  });

  test('rejects an invalid page size', () async {
    await expectLater(
      repository.getPage(const TrackQuery(pageSize: 0)),
      throwsArgumentError,
    );
  });

  test('rejects a negative offset', () async {
    await expectLater(
      repository.getPage(const TrackQuery(offset: -1)),
      throwsArgumentError,
    );
  });
}
