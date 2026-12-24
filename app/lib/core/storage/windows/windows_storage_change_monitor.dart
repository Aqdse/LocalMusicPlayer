import 'dart:io';

import 'package:path/path.dart' as p;

import '../storage_change_event.dart';

/// Windows filesystem watcher backed by Dart's native Directory.watch API.
///
/// The adapter deliberately reports observations only. It does not update
/// Media Library records or claim that the event stream is lossless.
final class WindowsStorageChangeMonitor implements StorageChangeMonitor {
  const WindowsStorageChangeMonitor();

  @override
  Stream<StorageChangeEvent> watch(String locator) async* {
    final absolute = p.normalize(p.absolute(locator));
    final type = await FileSystemEntity.type(absolute);
    final isFile = type == FileSystemEntityType.file;
    final directory = isFile ? p.dirname(absolute) : absolute;
    final watchedEntity = Directory(directory);
    final stream = watchedEntity.watch(
      events: FileSystemEvent.all,
      recursive: !isFile,
    );

    await for (final event in stream) {
      final reportedPath = p.isAbsolute(event.path)
          ? event.path
          : p.join(directory, event.path);
      final eventPath = p.normalize(p.absolute(reportedPath));
      if (isFile && !p.equals(eventPath, absolute)) continue;

      final kind = switch (event.type) {
        FileSystemEvent.create => StorageChangeKind.created,
        FileSystemEvent.modify => StorageChangeKind.modified,
        FileSystemEvent.delete => StorageChangeKind.deleted,
        FileSystemEvent.move => StorageChangeKind.moved,
        _ => StorageChangeKind.unknown,
      };
      yield StorageChangeEvent(kind: kind, path: eventPath);
    }
  }
}
