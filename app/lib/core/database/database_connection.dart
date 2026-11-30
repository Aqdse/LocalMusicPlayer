
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

LazyDatabase openConnection({
  Future<Directory> Function()? supportDirectoryProvider,
}) {
  return LazyDatabase(() async {
    final dbFolder = await (supportDirectoryProvider?.call() ??
        getApplicationSupportDirectory());

    final file = File(
      p.join(dbFolder.path, 'local_music_player.sqlite'),
    );

    return NativeDatabase.createInBackground(
      file,
      setup: (database) {
        database.execute('PRAGMA journal_mode = WAL');
        database.execute('PRAGMA foreign_keys = ON');
      },
    );
  });
}
