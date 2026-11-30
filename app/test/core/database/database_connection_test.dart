
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_database_connection_test_',
    );

    database = AppDatabase(
      openConnection(
        supportDirectoryProvider: () async => tempDirectory,
      ),
    );

    await database.customSelect('SELECT 1').get();
  });

  tearDown(() async {
    await database.close();

    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  test('SQLite uses Write-Ahead Logging', () async {
    final result = await database.customSelect(
      'PRAGMA journal_mode',
    ).get();

    expect(
      result.single.read<String>('journal_mode').toLowerCase(),
      'wal',
    );
  });

  test('SQLite foreign key enforcement is enabled', () async {
    final result = await database.customSelect(
      'PRAGMA foreign_keys',
    ).get();

    expect(result.single.read<int>('foreign_keys'), 1);
  });
}
