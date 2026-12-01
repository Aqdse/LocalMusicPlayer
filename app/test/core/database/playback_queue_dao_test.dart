import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_playback_queue_dao_test_',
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

  Future<void> addItem({
    required String queueItemId,
    required String trackId,
    String? preferredAudioFileId,
    int addedAt = 1000,
  }) async {
    await database.playbackQueueDao.addItem(
      queueItemId: queueItemId,
      trackId: trackId,
      preferredAudioFileId: preferredAudioFileId,
      addedAt: addedAt,
    );
  }

  Future<void> createTracks(List<String> trackIds) async {
    for (final trackId in trackIds) {
      await createTrack(trackId);
    }
  }

  test('returns an empty queue initially', () async {
    expect(await database.playbackQueueDao.getItems(), isEmpty);
    expect(await database.playbackQueueDao.count(), 0);
  });

  test('adds one item to the queue', () async {
    await createTrack('track-1');

    final insertedCount = await database.playbackQueueDao.addItem(
      queueItemId: 'item-1',
      trackId: 'track-1',
      addedAt: 1000,
    );

    final items = await database.playbackQueueDao.getItems();

    expect(insertedCount, 1);
    expect(items, hasLength(1));
    expect(items.first.queueItemId, 'item-1');
    expect(items.first.trackId, 'track-1');
    expect(items.first.preferredAudioFileId, isNull);
    expect(items.first.position, 0);
    expect(items.first.addedAt, 1000);
  });

  test('adds an item with its preferred Audio File', () async {
    await createTrack('track-1');
    await createAudioFile(audioFileId: 'audio-1', trackId: 'track-1');

    await addItem(
      queueItemId: 'item-1',
      trackId: 'track-1',
      preferredAudioFileId: 'audio-1',
    );

    final items = await database.playbackQueueDao.getItems();

    expect(items, hasLength(1));
    expect(items.first.preferredAudioFileId, 'audio-1');
  });

  test('appends multiple items and preserves input order', () async {
    await createTracks(['track-1', 'track-2', 'track-3']);

    final insertedCount = await database.playbackQueueDao.addItems([
      const PlaybackQueueItemInput(
        queueItemId: 'item-1',
        trackId: 'track-1',
        addedAt: 1000,
      ),
      const PlaybackQueueItemInput(
        queueItemId: 'item-2',
        trackId: 'track-2',
        addedAt: 2000,
      ),
      const PlaybackQueueItemInput(
        queueItemId: 'item-3',
        trackId: 'track-3',
        addedAt: 3000,
      ),
    ]);

    final items = await database.playbackQueueDao.getItems();

    expect(insertedCount, 3);
    expect(items.map((item) => item.queueItemId).toList(), [
      'item-1',
      'item-2',
      'item-3',
    ]);
    expect(items.map((item) => item.position).toList(), [0, 1, 2]);
  });

  test('appends items after existing queue entries', () async {
    await createTracks(['track-1', 'track-2', 'track-3']);

    await addItem(queueItemId: 'item-1', trackId: 'track-1');

    await database.playbackQueueDao.addItems([
      const PlaybackQueueItemInput(
        queueItemId: 'item-2',
        trackId: 'track-2',
        addedAt: 2000,
      ),
      const PlaybackQueueItemInput(
        queueItemId: 'item-3',
        trackId: 'track-3',
        addedAt: 3000,
      ),
    ]);

    final items = await database.playbackQueueDao.getItems();

    expect(items.map((item) => item.queueItemId).toList(), [
      'item-1',
      'item-2',
      'item-3',
    ]);
    expect(items.map((item) => item.position).toList(), [0, 1, 2]);
  });

  test('allows duplicate Track IDs as separate queue entries', () async {
    await createTrack('track-1');

    await database.playbackQueueDao.addItems([
      const PlaybackQueueItemInput(
        queueItemId: 'item-1',
        trackId: 'track-1',
        addedAt: 1000,
      ),
      const PlaybackQueueItemInput(
        queueItemId: 'item-2',
        trackId: 'track-1',
        addedAt: 2000,
      ),
    ]);

    final items = await database.playbackQueueDao.getItems();

    expect(items, hasLength(2));
    expect(items.map((item) => item.trackId).toList(), ['track-1', 'track-1']);
    expect(items.map((item) => item.queueItemId).toList(), [
      'item-1',
      'item-2',
    ]);
  });

  test('inserts multiple items at the beginning and preserves order', () async {
    await createTracks(['track-1', 'track-2', 'track-3', 'track-4']);

    await addItem(queueItemId: 'item-3', trackId: 'track-3');
    await addItem(queueItemId: 'item-4', trackId: 'track-4');

    final insertedCount = await database.playbackQueueDao.insertNextItems([
      const PlaybackQueueItemInput(
        queueItemId: 'item-1',
        trackId: 'track-1',
        addedAt: 1000,
      ),
      const PlaybackQueueItemInput(
        queueItemId: 'item-2',
        trackId: 'track-2',
        addedAt: 2000,
      ),
    ]);

    final items = await database.playbackQueueDao.getItems();

    expect(insertedCount, 2);
    expect(items.map((item) => item.queueItemId).toList(), [
      'item-1',
      'item-2',
      'item-3',
      'item-4',
    ]);
    expect(items.map((item) => item.position).toList(), [0, 1, 2, 3]);
  });

  test('returns zero when adding an empty list', () async {
    expect(await database.playbackQueueDao.addItems([]), 0);
    expect(await database.playbackQueueDao.count(), 0);
  });

  test('returns zero when inserting an empty list', () async {
    expect(await database.playbackQueueDao.insertNextItems([]), 0);
    expect(await database.playbackQueueDao.count(), 0);
  });

  test('rejects duplicate queue item IDs in one request', () async {
    await createTrack('track-1');

    await expectLater(
      database.playbackQueueDao.addItems([
        const PlaybackQueueItemInput(
          queueItemId: 'item-1',
          trackId: 'track-1',
          addedAt: 1000,
        ),
        const PlaybackQueueItemInput(
          queueItemId: 'item-1',
          trackId: 'track-1',
          addedAt: 2000,
        ),
      ]),
      throwsArgumentError,
    );

    expect(await database.playbackQueueDao.getItems(), isEmpty);
  });

  test('rejects adding an item for a missing Track', () async {
    await expectLater(
      addItem(queueItemId: 'item-1', trackId: 'missing'),
      throwsA(isA<Exception>()),
    );

    expect(await database.playbackQueueDao.getItems(), isEmpty);
  });

  test('rejects an Audio File belonging to another Track', () async {
    await createTracks(['track-1', 'track-2']);
    await createAudioFile(audioFileId: 'audio-1', trackId: 'track-1');

    await expectLater(
      addItem(
        queueItemId: 'item-1',
        trackId: 'track-2',
        preferredAudioFileId: 'audio-1',
      ),
      throwsA(isA<Exception>()),
    );

    expect(await database.playbackQueueDao.getItems(), isEmpty);
  });

  test('removes an item and normalizes remaining positions', () async {
    await createTracks(['track-1', 'track-2', 'track-3']);

    await database.playbackQueueDao.addItems([
      const PlaybackQueueItemInput(
        queueItemId: 'item-1',
        trackId: 'track-1',
        addedAt: 1000,
      ),
      const PlaybackQueueItemInput(
        queueItemId: 'item-2',
        trackId: 'track-2',
        addedAt: 2000,
      ),
      const PlaybackQueueItemInput(
        queueItemId: 'item-3',
        trackId: 'track-3',
        addedAt: 3000,
      ),
    ]);

    final removedCount = await database.playbackQueueDao.removeById('item-2');

    final items = await database.playbackQueueDao.getItems();

    expect(removedCount, 1);
    expect(items.map((item) => item.queueItemId).toList(), [
      'item-1',
      'item-3',
    ]);
    expect(items.map((item) => item.position).toList(), [0, 1]);
  });

  test('returns zero when removing a missing item', () async {
    expect(await database.playbackQueueDao.removeById('missing'), 0);
  });

  test('moves an item to a new position', () async {
    await createTracks(['track-1', 'track-2', 'track-3']);

    await database.playbackQueueDao.addItems([
      const PlaybackQueueItemInput(
        queueItemId: 'item-1',
        trackId: 'track-1',
        addedAt: 1000,
      ),
      const PlaybackQueueItemInput(
        queueItemId: 'item-2',
        trackId: 'track-2',
        addedAt: 2000,
      ),
      const PlaybackQueueItemInput(
        queueItemId: 'item-3',
        trackId: 'track-3',
        addedAt: 3000,
      ),
    ]);

    final moved = await database.playbackQueueDao.moveItem(
      queueItemId: 'item-3',
      newPosition: 0,
    );

    final items = await database.playbackQueueDao.getItems();

    expect(moved, isTrue);
    expect(items.map((item) => item.queueItemId).toList(), [
      'item-3',
      'item-1',
      'item-2',
    ]);
    expect(items.map((item) => item.position).toList(), [0, 1, 2]);
  });

  test('preserves item data when moving an item', () async {
    await createTracks(['track-1', 'track-2']);

    await database.playbackQueueDao.addItems([
      const PlaybackQueueItemInput(
        queueItemId: 'item-1',
        trackId: 'track-1',
        addedAt: 1000,
      ),
      const PlaybackQueueItemInput(
        queueItemId: 'item-2',
        trackId: 'track-2',
        addedAt: 2000,
      ),
    ]);

    await database.playbackQueueDao.moveItem(
      queueItemId: 'item-2',
      newPosition: 0,
    );

    final items = await database.playbackQueueDao.getItems();

    expect(items.first.queueItemId, 'item-2');
    expect(items.first.trackId, 'track-2');
    expect(items.first.addedAt, 2000);
  });

  test('returns false when moving a missing item', () async {
    expect(
      await database.playbackQueueDao.moveItem(
        queueItemId: 'missing',
        newPosition: 0,
      ),
      isFalse,
    );
  });

  test('rejects a position outside the queue range', () async {
    await createTrack('track-1');
    await addItem(queueItemId: 'item-1', trackId: 'track-1');

    await expectLater(
      database.playbackQueueDao.moveItem(queueItemId: 'item-1', newPosition: 1),
      throwsArgumentError,
    );

    final items = await database.playbackQueueDao.getItems();

    expect(items.single.position, 0);
  });

  test('takeNext returns and removes the first item', () async {
    await createTracks(['track-1', 'track-2', 'track-3']);

    await database.playbackQueueDao.addItems([
      const PlaybackQueueItemInput(
        queueItemId: 'item-1',
        trackId: 'track-1',
        addedAt: 1000,
      ),
      const PlaybackQueueItemInput(
        queueItemId: 'item-2',
        trackId: 'track-2',
        addedAt: 2000,
      ),
      const PlaybackQueueItemInput(
        queueItemId: 'item-3',
        trackId: 'track-3',
        addedAt: 3000,
      ),
    ]);

    final nextItem = await database.playbackQueueDao.takeNext();
    final remainingItems = await database.playbackQueueDao.getItems();

    expect(nextItem, isNotNull);
    expect(nextItem!.queueItemId, 'item-1');
    expect(nextItem.trackId, 'track-1');

    expect(remainingItems.map((item) => item.queueItemId).toList(), [
      'item-2',
      'item-3',
    ]);
    expect(remainingItems.map((item) => item.position).toList(), [0, 1]);
  });

  test('takeNext returns null for an empty queue', () async {
    expect(await database.playbackQueueDao.takeNext(), isNull);
  });

  test('clear removes all queue items', () async {
    await createTracks(['track-1', 'track-2']);

    await database.playbackQueueDao.addItems([
      const PlaybackQueueItemInput(
        queueItemId: 'item-1',
        trackId: 'track-1',
        addedAt: 1000,
      ),
      const PlaybackQueueItemInput(
        queueItemId: 'item-2',
        trackId: 'track-2',
        addedAt: 2000,
      ),
    ]);

    final deletedCount = await database.playbackQueueDao.clear();

    expect(deletedCount, 2);
    expect(await database.playbackQueueDao.getItems(), isEmpty);
    expect(await database.playbackQueueDao.count(), 0);
  });

  test('clear returns zero for an empty queue', () async {
    expect(await database.playbackQueueDao.clear(), 0);
  });

  test('count returns the current number of queue items', () async {
    await createTracks(['track-1', 'track-2']);

    expect(await database.playbackQueueDao.count(), 0);

    await addItem(queueItemId: 'item-1', trackId: 'track-1');
    await addItem(queueItemId: 'item-2', trackId: 'track-2');

    expect(await database.playbackQueueDao.count(), 2);
  });

  test('deleting a Track cascades its queue items', () async {
    await createTracks(['track-1', 'track-2']);

    await database.playbackQueueDao.addItems([
      const PlaybackQueueItemInput(
        queueItemId: 'item-1',
        trackId: 'track-1',
        addedAt: 1000,
      ),
      const PlaybackQueueItemInput(
        queueItemId: 'item-2',
        trackId: 'track-2',
        addedAt: 2000,
      ),
    ]);

    await database.customStatement('DELETE FROM tracks WHERE track_id = ?', [
      'track-1',
    ]);

    final items = await database.playbackQueueDao.getItems();

    expect(items, hasLength(1));
    expect(items.single.queueItemId, 'item-2');
    expect(items.single.position, 1);
  });
}
