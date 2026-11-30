
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_music_sources_dao_test_',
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

  Future<void> insertTestSource({
    String sourceId = 'source-1',
    String normalizedUri = 'file:///music',
  }) async {
    await database.musicSourcesDao.addSource(
      sourceId: sourceId,
      sourceUri: normalizedUri,
      normalizedSourceUri: normalizedUri,
      displayName: 'Music folder',
      sourceType: 'folder',
      accessStatus: 'available',
      addedAt: 1000,
    );
  }

  test('adds and retrieves a music source', () async {
    await insertTestSource();

    final source = await database.musicSourcesDao.getById('source-1');

    expect(source, isNotNull);
    expect(source!.displayName, 'Music folder');
    expect(source.sourceType, 'folder');
    expect(source.accessStatus, 'available');
    expect(source.isEnabled, 1);
    expect(source.deletedAt, isNull);
  });

  test('returns only active sources', () async {
    await insertTestSource();
    await insertTestSource(
      sourceId: 'source-2',
      normalizedUri: 'file:///other-music',
    );

    await database.musicSourcesDao.softDelete(
      sourceId: 'source-2',
      deletedAt: 2000,
    );

    final sources = await database.musicSourcesDao.getActiveSources();

    expect(sources, hasLength(1));
    expect(sources.single.sourceId, 'source-1');
  });

  test('updates source access status', () async {
    await insertTestSource();

    final updated = await database.musicSourcesDao.updateAccessStatus(
      sourceId: 'source-1',
      accessStatus: 'permission_denied',
    );

    final source = await database.musicSourcesDao.getById('source-1');

    expect(updated, 1);
    expect(source!.accessStatus, 'permission_denied');
  });

  test('enables and disables an active source', () async {
    await insertTestSource();

    final disabled = await database.musicSourcesDao.setEnabled(
      sourceId: 'source-1',
      enabled: false,
    );

    var source = await database.musicSourcesDao.getById('source-1');

    expect(disabled, 1);
    expect(source!.isEnabled, 0);

    final enabled = await database.musicSourcesDao.setEnabled(
      sourceId: 'source-1',
      enabled: true,
    );

    source = await database.musicSourcesDao.getById('source-1');

    expect(enabled, 1);
    expect(source!.isEnabled, 1);
  });

  test('soft-deletes a source without physically removing it', () async {
    await insertTestSource();

    final deleted = await database.musicSourcesDao.softDelete(
      sourceId: 'source-1',
      deletedAt: 3000,
    );

    final source = await database.musicSourcesDao.getById('source-1');
    final activeSources =
        await database.musicSourcesDao.getActiveSources();

    expect(deleted, 1);
    expect(source, isNotNull);
    expect(source!.deletedAt, 3000);
    expect(activeSources, isEmpty);
  });

  test('does not update a soft-deleted source', () async {
    await insertTestSource();

    await database.musicSourcesDao.softDelete(
      sourceId: 'source-1',
      deletedAt: 3000,
    );

    final updated = await database.musicSourcesDao.setEnabled(
      sourceId: 'source-1',
      enabled: false,
    );

    expect(updated, 0);
  });

  test('allows re-adding a soft-deleted source URI', () async {
    await insertTestSource();

    await database.musicSourcesDao.softDelete(
      sourceId: 'source-1',
      deletedAt: 3000,
    );

    await insertTestSource(
      sourceId: 'source-2',
      normalizedUri: 'file:///music',
    );

    final sources = await database.musicSourcesDao.getActiveSources();

    expect(sources, hasLength(1));
    expect(sources.single.sourceId, 'source-2');
  });
}
