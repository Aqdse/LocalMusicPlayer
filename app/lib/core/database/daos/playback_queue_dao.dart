import 'package:drift/drift.dart';

import '../database.dart';

/// Input data for adding one item to the persistent playback queue.
///
/// Queue position is assigned by [PlaybackQueueDao].
class PlaybackQueueItemInput {
  const PlaybackQueueItemInput({
    required this.queueItemId,
    required this.trackId,
    required this.addedAt,
    this.preferredAudioFileId,
  });

  final String queueItemId;
  final String trackId;
  final String? preferredAudioFileId;
  final int addedAt;
}

class PlaybackQueueDao extends DatabaseAccessor<AppDatabase> {
  PlaybackQueueDao(super.attachedDatabase);

  /// Returns all queue items in playback order.
  Future<List<PlaybackQueueItem>> getItems() {
    return (attachedDatabase.select(attachedDatabase.playbackQueueItems)
          ..orderBy([
            (item) => OrderingTerm.asc(item.position),
            (item) => OrderingTerm.asc(item.queueItemId),
          ]))
        .get();
  }

  /// Adds one item to the end of the persistent queue.
  Future<int> addItem({
    required String queueItemId,
    required String trackId,
    String? preferredAudioFileId,
    required int addedAt,
  }) {
    return addItems([
      PlaybackQueueItemInput(
        queueItemId: queueItemId,
        trackId: trackId,
        preferredAudioFileId: preferredAudioFileId,
        addedAt: addedAt,
      ),
    ]);
  }

  /// Adds multiple items to the end of the queue, preserving input order.
  ///
  /// Returns the number of inserted items.
  Future<int> addItems(List<PlaybackQueueItemInput> items) async {
    if (items.isEmpty) {
      return 0;
    }

    _validateUniqueInputIds(items);

    return attachedDatabase.transaction(() async {
      final currentItems = await getItems();
      final currentIds = currentItems.map((item) => item.queueItemId).toList();

      final nextPosition = currentItems.isEmpty
          ? 0
          : currentItems
                    .map((item) => item.position)
                    .reduce((a, b) => a > b ? a : b) +
                1;

      for (var index = 0; index < items.length; index++) {
        final item = items[index];

        await attachedDatabase
            .into(attachedDatabase.playbackQueueItems)
            .insert(
              PlaybackQueueItemsCompanion.insert(
                queueItemId: item.queueItemId,
                trackId: item.trackId,
                preferredAudioFileId: Value(item.preferredAudioFileId),
                position: nextPosition + index,
                addedAt: item.addedAt,
              ),
            );
      }

      final orderedIds = <String>[
        ...currentIds,
        ...items.map((item) => item.queueItemId),
      ];

      await _normalizePositions(orderedIds);

      return items.length;
    });
  }

  /// Inserts multiple items at the beginning of the queue.
  ///
  /// Input order is preserved and existing items retain their relative order.
  /// Returns the number of inserted items.
  Future<int> insertNextItems(List<PlaybackQueueItemInput> items) async {
    if (items.isEmpty) {
      return 0;
    }

    _validateUniqueInputIds(items);

    return attachedDatabase.transaction(() async {
      final currentItems = await getItems();
      final currentIds = currentItems.map((item) => item.queueItemId).toList();

      final nextPosition = currentItems.isEmpty
          ? 0
          : currentItems
                    .map((item) => item.position)
                    .reduce((a, b) => a > b ? a : b) +
                1;

      for (var index = 0; index < items.length; index++) {
        final item = items[index];

        await attachedDatabase
            .into(attachedDatabase.playbackQueueItems)
            .insert(
              PlaybackQueueItemsCompanion.insert(
                queueItemId: item.queueItemId,
                trackId: item.trackId,
                preferredAudioFileId: Value(item.preferredAudioFileId),
                position: nextPosition + index,
                addedAt: item.addedAt,
              ),
            );
      }

      final orderedIds = <String>[
        ...items.map((item) => item.queueItemId),
        ...currentIds,
      ];

      await _normalizePositions(orderedIds);

      return items.length;
    });
  }

  /// Removes a specific queue entry by its unique ID.
  ///
  /// Remaining positions are normalized to 0..N-1.
  /// Returns 0 if the item does not exist, otherwise 1.
  Future<int> removeById(String queueItemId) {
    return attachedDatabase.transaction(() async {
      final currentItems = await getItems();

      final exists = currentItems.any(
        (item) => item.queueItemId == queueItemId,
      );

      if (!exists) {
        return 0;
      }

      await (attachedDatabase.delete(
        attachedDatabase.playbackQueueItems,
      )..where((item) => item.queueItemId.equals(queueItemId))).go();

      final remainingIds = currentItems
          .where((item) => item.queueItemId != queueItemId)
          .map((item) => item.queueItemId)
          .toList();

      await _normalizePositions(remainingIds);

      return 1;
    });
  }

  /// Moves a queue entry to the specified zero-based position.
  ///
  /// The item ID and all item data are preserved.
  /// Returns false if the item does not exist.
  ///
  /// Throws ArgumentError if [newPosition] is outside the current queue range.
  Future<bool> moveItem({
    required String queueItemId,
    required int newPosition,
  }) {
    return attachedDatabase.transaction(() async {
      final currentItems = await getItems();

      final currentIndex = currentItems.indexWhere(
        (item) => item.queueItemId == queueItemId,
      );

      if (currentIndex == -1) {
        return false;
      }

      if (newPosition < 0 || newPosition >= currentItems.length) {
        throw ArgumentError.value(
          newPosition,
          'newPosition',
          'Must be within the current queue range.',
        );
      }

      if (currentIndex == newPosition) {
        return true;
      }

      final orderedIds = currentItems.map((item) => item.queueItemId).toList();

      final movedId = orderedIds.removeAt(currentIndex);
      orderedIds.insert(newPosition, movedId);

      await _normalizePositions(orderedIds);

      return true;
    });
  }

  /// Returns and removes the first queue item atomically.
  ///
  /// Remaining positions are normalized to 0..N-1.
  /// Returns null if the queue is empty.
  Future<PlaybackQueueItem?> takeNext() {
    return attachedDatabase.transaction(() async {
      final currentItems = await getItems();

      if (currentItems.isEmpty) {
        return null;
      }

      final firstItem = currentItems.first;

      await (attachedDatabase.delete(
        attachedDatabase.playbackQueueItems,
      )..where((item) => item.queueItemId.equals(firstItem.queueItemId))).go();

      final remainingIds = currentItems
          .skip(1)
          .map((item) => item.queueItemId)
          .toList();

      await _normalizePositions(remainingIds);

      return firstItem;
    });
  }

  /// Removes all items from the persistent queue.
  ///
  /// Returns the number of deleted items.
  Future<int> clear() {
    return attachedDatabase.delete(attachedDatabase.playbackQueueItems).go();
  }

  /// Returns the number of items in the persistent queue.
  Future<int> count() async {
    final result = await attachedDatabase
        .customSelect(
          'SELECT COUNT(*) AS item_count FROM playback_queue_items',
          readsFrom: {attachedDatabase.playbackQueueItems},
        )
        .getSingle();

    return result.read<int>('item_count');
  }

  /// Reassigns positions according to [orderedIds].
  ///
  /// Must be called inside a transaction. Items are first moved to a
  /// temporary range to avoid conflicts with the UNIQUE(position) index.
  Future<void> _normalizePositions(List<String> orderedIds) async {
    if (orderedIds.isEmpty) {
      return;
    }

    final currentItems = await getItems();

    if (currentItems.length != orderedIds.length) {
      throw StateError('Queue contents changed during position normalization.');
    }

    final currentIds = currentItems.map((item) => item.queueItemId).toSet();
    final orderedIdSet = orderedIds.toSet();

    if (orderedIdSet.length != orderedIds.length ||
        !orderedIdSet.containsAll(currentIds)) {
      throw StateError(
        'Position normalization requires every queue item exactly once.',
      );
    }

    final maxPosition = currentItems
        .map((item) => item.position)
        .reduce((a, b) => a > b ? a : b);

    final offset = maxPosition + currentItems.length + 1;

    // First move every item into a temporary range.
    for (final item in currentItems) {
      await (attachedDatabase.update(
        attachedDatabase.playbackQueueItems,
      )..where((row) => row.queueItemId.equals(item.queueItemId))).write(
        PlaybackQueueItemsCompanion(position: Value(item.position + offset)),
      );
    }

    // Then assign the final normalized positions.
    for (var index = 0; index < orderedIds.length; index++) {
      final itemId = orderedIds[index];

      await (attachedDatabase.update(attachedDatabase.playbackQueueItems)
            ..where((row) => row.queueItemId.equals(itemId)))
          .write(PlaybackQueueItemsCompanion(position: Value(index)));
    }
  }

  void _validateUniqueInputIds(List<PlaybackQueueItemInput> items) {
    final ids = items.map((item) => item.queueItemId).toSet();

    if (ids.length != items.length) {
      throw ArgumentError('Queue item IDs in a single request must be unique.');
    }
  }
}
