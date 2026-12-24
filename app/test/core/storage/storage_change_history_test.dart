import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/storage/storage_change_event.dart';
import 'package:local_music_player/core/storage/storage_change_history.dart';
import 'package:local_music_player/core/storage/storage_resource_ref.dart';

final class _FakeMonitor implements StorageChangeMonitor {
  final List<StreamController<StorageChangeEvent>> controllers =
      <StreamController<StorageChangeEvent>>[];

  StreamController<StorageChangeEvent> get controller => controllers.last;

  Future<void> closeAll() async {
    for (final controller in controllers) {
      await controller.close();
    }
  }

  @override
  Stream<StorageChangeEvent> watch(String locator) {
    final controller = StreamController<StorageChangeEvent>();
    controllers.add(controller);
    return controller.stream;
  }
}

void main() {
  group('StorageChangeHistory', () {
    const folder = StorageFolderRef(
      locator: r'C:\Music',
      normalizedLocator: r'c:\music',
    );

    test('starts invalid and becomes valid only after quiet Full baseline', () async {
      final monitor = _FakeMonitor();
      final history = StorageChangeHistory(monitor);
      expect(history.isInvalidated('source-1'), isTrue);

      await history.ensureWatching(sourceId: 'source-1', resource: folder);
      final generation = history.beginFullBaseline('source-1');
      history.completeFullBaseline('source-1', generation);

      expect(history.isInvalidated('source-1'), isFalse);
      await history.dispose();
      await monitor.closeAll();
    });

    test('any filesystem event invalidates the baseline', () async {
      final monitor = _FakeMonitor();
      final history = StorageChangeHistory(monitor);
      await history.ensureWatching(sourceId: 'source-1', resource: folder);
      final generation = history.beginFullBaseline('source-1');

      monitor.controller.add(const StorageChangeEvent(
        kind: StorageChangeKind.moved,
        path: r'C:\Music\old.mp3',
      ));
      await Future<void>.delayed(Duration.zero);
      history.completeFullBaseline('source-1', generation);

      expect(history.isInvalidated('source-1'), isTrue);
      await history.dispose();
      await monitor.controller.close();
    });

    test('watcher completion invalidates continuity', () async {
      final monitor = _FakeMonitor();
      final history = StorageChangeHistory(monitor);
      await history.ensureWatching(sourceId: 'source-1', resource: folder);
      final generation = history.beginFullBaseline('source-1');

      await monitor.controller.close();
      await Future<void>.delayed(Duration.zero);
      history.completeFullBaseline('source-1', generation);

      expect(history.isInvalidated('source-1'), isTrue);
      await history.dispose();
    });

    test('watcher errors invalidate continuity', () async {
      final monitor = _FakeMonitor();
      final history = StorageChangeHistory(monitor);
      await history.ensureWatching(sourceId: 'source-1', resource: folder);
      final generation = history.beginFullBaseline('source-1');

      monitor.controller.addError(StateError('watcher overflow'));
      await Future<void>.delayed(Duration.zero);
      history.completeFullBaseline('source-1', generation);

      expect(history.isInvalidated('source-1'), isTrue);
      await history.dispose();
      await monitor.controller.close();
    });

    test('explicit Source access loss invalidates continuity', () async {
      final monitor = _FakeMonitor();
      final history = StorageChangeHistory(monitor);
      await history.ensureWatching(sourceId: 'source-1', resource: folder);
      final generation = history.beginFullBaseline('source-1');
      history.completeFullBaseline('source-1', generation);
      expect(history.isInvalidated('source-1'), isFalse);

      history.invalidate('source-1');
      expect(history.isInvalidated('source-1'), isTrue);
      await history.ensureWatching(sourceId: 'source-1', resource: folder);
      expect(monitor.controllers, hasLength(2));
      expect(history.isInvalidated('source-1'), isTrue);
      await history.dispose();
      await monitor.controller.close();
    });

    test('reconnect after watcher loss does not restore old history', () async {
      final first = _FakeMonitor();
      final history = StorageChangeHistory(first);
      await history.ensureWatching(sourceId: 'source-1', resource: folder);
      await first.closeAll();
      await Future<void>.delayed(Duration.zero);
      expect(history.isInvalidated('source-1'), isTrue);

      // A replacement monitor models the next platform watcher instance.
      // The old continuity is not reused when a watch is recreated.
      await history.ensureWatching(
        sourceId: 'source-1',
        resource: const StorageFolderRef(
          locator: r'D:\Music',
          normalizedLocator: r'd:\music',
        ),
      );
      expect(history.isInvalidated('source-1'), isTrue);
      await history.dispose();
      await first.closeAll();
    });

    test('platform without a watcher always remains invalid', () async {
      final history = StorageChangeHistory(null);
      await history.ensureWatching(sourceId: 'source-1', resource: folder);
      final generation = history.beginFullBaseline('source-1');
      history.completeFullBaseline('source-1', generation);

      expect(history.isInvalidated('source-1'), isTrue);
      await history.dispose();
    });

    test('resource change invalidates and replaces the watch', () async {
      final monitor = _FakeMonitor();
      final history = StorageChangeHistory(monitor);
      await history.ensureWatching(sourceId: 'source-1', resource: folder);
      final other = StorageFolderRef(
        locator: r'D:\Music',
        normalizedLocator: r'd:\music',
      );

      await history.ensureWatching(sourceId: 'source-1', resource: other);
      expect(history.isInvalidated('source-1'), isTrue);
      await history.dispose();
      await monitor.controller.close();
    });
  });
}
