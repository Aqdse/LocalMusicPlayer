import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/app/app_dependencies.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/models/scan_run_record.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late AppDependencies dependencies;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_app_dependencies_test_',
    );
    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );
    await database.customSelect('SELECT 1').get();
    dependencies = AppDependencies(database: database);
  });

  tearDown(() async {
    await dependencies.dispose();
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  test('startup recovery is awaited and idempotent', () async {
    await database.musicSourcesDao.addSource(
      sourceId: 'source-1',
      sourceUri: 'file:///music',
      normalizedSourceUri: 'file:///music',
      displayName: 'Music',
      sourceType: 'folder',
      accessStatus: 'available',
      addedAt: 1000,
    );
    await database.sourceScanDao.createScanRun(
      scanId: 'scan-running',
      sourceId: 'source-1',
      scanType: 'full',
      createdAt: 2000,
    );
    await database.sourceScanDao.markStarted(
      scanId: 'scan-running',
      startedAt: 3000,
    );

    await Future.wait([dependencies.initialize(), dependencies.initialize()]);

    final run = await database.sourceScanDao.getById('scan-running');
    expect(run?.status, 'paused');
  });

  test('Scanner is unavailable until a platform processor is provided', () {
    expect(dependencies.mediaLibraryScanner, isNull);
  });

  test('dispose can be called more than once', () async {
    await dependencies.dispose();
    await dependencies.dispose();
  });
}
