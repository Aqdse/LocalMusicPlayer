
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('lmp_tags_dao_test_');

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

  Future<void> createTag({
    String tagId = 'tag-1',
    String name = 'Test Tag',
    String normalizedName = 'test tag',
    String? color,
    int createdAt = 1000,
    int updatedAt = 1000,
  }) {
    return database.tagsDao.createTag(
      tagId: tagId,
      name: name,
      normalizedName: normalizedName,
      color: color,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Future<void> createTrack({
    String trackId = 'track-1',
    int createdAt = 1000,
  }) {
    return database.tracksDao.createTrack(
      trackId: trackId,
      createdAt: createdAt,
    );
  }

  Future<int> assignTag({
    String trackId = 'track-1',
    String tagId = 'tag-1',
    int assignedAt = 1000,
  }) {
    return database.tagsDao.addTagToTrack(
      trackId: trackId,
      tagId: tagId,
      assignedAt: assignedAt,
    );
  }

  test('creates and retrieves a Tag', () async {
    await createTag(color: '#FF0000', updatedAt: 2000);

    final tag = await database.tagsDao.getById('tag-1');

    expect(tag, isNotNull);
    expect(tag!.tagId, 'tag-1');
    expect(tag.name, 'Test Tag');
    expect(tag.normalizedName, 'test tag');
    expect(tag.color, '#FF0000');
    expect(tag.createdAt, 1000);
    expect(tag.updatedAt, 2000);
  });

  test('creates a Tag without a color', () async {
    await createTag();

    final tag = await database.tagsDao.getById('tag-1');

    expect(tag, isNotNull);
    expect(tag!.color, isNull);
  });

  test('returns null when a Tag does not exist', () async {
    final tag = await database.tagsDao.getById('missing');

    expect(tag, isNull);
  });

  test('returns Tags matching supplied IDs', () async {
    await createTag(
      tagId: 'tag-3',
      normalizedName: 'tag three',
      createdAt: 3000,
    );
    await createTag(
      tagId: 'tag-1',
      normalizedName: 'tag one',
      createdAt: 1000,
    );
    await createTag(
      tagId: 'tag-2',
      normalizedName: 'tag two',
      createdAt: 2000,
    );

    final tags = await database.tagsDao.getByIds(['tag-3', 'tag-1']);

    expect(tags.map((tag) => tag.tagId).toList(), ['tag-1', 'tag-3']);
  });

  test('returns an empty list for an empty ID list', () async {
    await createTag();

    final tags = await database.tagsDao.getByIds([]);

    expect(tags, isEmpty);
  });

  test('finds a Tag by exact normalized name', () async {
    await createTag(normalizedName: 'favorite');

    final tag = await database.tagsDao.getByNormalizedName('favorite');

    expect(tag, isNotNull);
    expect(tag!.tagId, 'tag-1');
  });

  test('returns null for an unknown normalized name', () async {
    final tag = await database.tagsDao.getByNormalizedName('missing');

    expect(tag, isNull);
  });

  test('rejects duplicate normalized names', () async {
    await createTag(tagId: 'tag-1', normalizedName: 'favorite');

    await expectLater(
      createTag(tagId: 'tag-2', normalizedName: 'favorite'),
      throwsA(anything),
    );

    expect(await database.tagsDao.countAll(), 1);
  });

  test('returns all Tags in deterministic order', () async {
    await createTag(tagId: 'tag-3', name: 'Beta', normalizedName: 'beta');
    await createTag(
      tagId: 'tag-2',
      name: 'Alpha B',
      normalizedName: 'alpha b',
    );
    await createTag(
      tagId: 'tag-1',
      name: 'Alpha A',
      normalizedName: 'alpha a',
    );

    final tags = await database.tagsDao.getAll();

    expect(tags.map((tag) => tag.tagId).toList(), ['tag-1', 'tag-2', 'tag-3']);
  });

  test('updates Tag fields and can clear its color', () async {
    await createTag(color: '#FF0000');

    final updatedCount = await database.tagsDao.updateTag(
      tagId: 'tag-1',
      name: 'Updated Tag',
      normalizedName: 'updated tag',
      color: null,
      updatedAt: 2000,
    );

    expect(updatedCount, 1);

    final tag = await database.tagsDao.getById('tag-1');

    expect(tag, isNotNull);
    expect(tag!.name, 'Updated Tag');
    expect(tag.normalizedName, 'updated tag');
    expect(tag.color, isNull);
    expect(tag.createdAt, 1000);
    expect(tag.updatedAt, 2000);
  });

  test('updating a missing Tag returns zero', () async {
    final updatedCount = await database.tagsDao.updateTag(
      tagId: 'missing',
      name: 'Updated Tag',
      normalizedName: 'updated tag',
      color: null,
      updatedAt: 2000,
    );

    expect(updatedCount, 0);
  });

  test('deletes an unassigned Tag', () async {
    await createTag();

    final deletedCount = await database.tagsDao.deleteTag('tag-1');

    expect(deletedCount, 1);
    expect(await database.tagsDao.getById('tag-1'), isNull);
  });

  test('deleting a Tag cascades its Track assignments', () async {
    await createTag();
    await createTrack();
    await assignTag();

    final deletedCount = await database.tagsDao.deleteTag('tag-1');

    expect(deletedCount, 1);
    expect(await database.tagsDao.getById('tag-1'), isNull);
    expect(await database.tagsDao.getTagsForTrack('track-1'), isEmpty);

    // The Track is not owned by the Tag.
    expect(await database.tracksDao.getById('track-1'), isNotNull);
  });

  test('deleting a missing Tag returns zero', () async {
    final deletedCount = await database.tagsDao.deleteTag('missing');

    expect(deletedCount, 0);
  });

  test('assigns a Tag to a Track', () async {
    await createTag();
    await createTrack();

    final insertedCount = await assignTag(assignedAt: 2000);

    expect(insertedCount, 1);

    final links = await database.select(database.trackTags).get();

    expect(links, hasLength(1));
    expect(links.single.trackId, 'track-1');
    expect(links.single.tagId, 'tag-1');
    expect(links.single.assignedAt, 2000);
  });

  test('rejects duplicate assignment of the same Tag to a Track', () async {
    await createTag();
    await createTrack();
    await assignTag();

    await expectLater(assignTag(), throwsA(anything));

    expect(await database.tagsDao.getTagsForTrack('track-1'), hasLength(1));
  });

  test('rejects assignment to a missing Track', () async {
    await createTag();

    await expectLater(assignTag(trackId: 'missing'), throwsA(anything));
  });

  test('rejects assignment of a missing Tag', () async {
    await createTrack();

    await expectLater(assignTag(tagId: 'missing'), throwsA(anything));
  });

  test('returns Tags assigned to a Track in deterministic order', () async {
    await createTag(tagId: 'tag-b', name: 'Beta', normalizedName: 'beta');
    await createTag(
      tagId: 'tag-a2',
      name: 'Alpha B',
      normalizedName: 'alpha b',
    );
    await createTag(
      tagId: 'tag-a1',
      name: 'Alpha A',
      normalizedName: 'alpha a',
    );
    await createTrack();

    await assignTag(tagId: 'tag-b');
    await assignTag(tagId: 'tag-a2');
    await assignTag(tagId: 'tag-a1');

    final tags = await database.tagsDao.getTagsForTrack('track-1');

    expect(tags.map((tag) => tag.tagId).toList(), [
      'tag-a1',
      'tag-a2',
      'tag-b',
    ]);
  });

  test('returns Tracks assigned to a Tag in deterministic order', () async {
    await createTag();
    await createTrack(trackId: 'track-3', createdAt: 3000);
    await createTrack(trackId: 'track-1', createdAt: 1000);
    await createTrack(trackId: 'track-2', createdAt: 2000);

    await assignTag(trackId: 'track-3');
    await assignTag(trackId: 'track-1');
    await assignTag(trackId: 'track-2');

    final tracks = await database.tagsDao.getTracksForTag('tag-1');

    expect(tracks.map((track) => track.trackId).toList(), [
      'track-1',
      'track-2',
      'track-3',
    ]);
  });

  test('removes a Tag assignment without deleting either entity', () async {
    await createTag();
    await createTrack();
    await assignTag();

    final removedCount = await database.tagsDao.removeTagFromTrack(
      trackId: 'track-1',
      tagId: 'tag-1',
    );

    expect(removedCount, 1);
    expect(await database.tagsDao.getTagsForTrack('track-1'), isEmpty);
    expect(await database.tagsDao.getById('tag-1'), isNotNull);
    expect(await database.tracksDao.getById('track-1'), isNotNull);
  });

  test('removing a missing assignment returns zero', () async {
    final removedCount = await database.tagsDao.removeTagFromTrack(
      trackId: 'track-1',
      tagId: 'tag-1',
    );

    expect(removedCount, 0);
  });

  test('counts all Tags', () async {
    expect(await database.tagsDao.countAll(), 0);

    await createTag(tagId: 'tag-1', normalizedName: 'tag one');
    await createTag(tagId: 'tag-2', normalizedName: 'tag two');
    await createTag(tagId: 'tag-3', normalizedName: 'tag three');

    expect(await database.tagsDao.countAll(), 3);
  });
}
