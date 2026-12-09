import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/contracts/music_source_repository.dart';
import 'package:local_music_player/core/database/models/music_source_record.dart';
import 'package:local_music_player/core/database/repositories/drift_music_source_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late MusicSourceRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_music_source_repository_test_',
    );

    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );

    await database.customSelect('SELECT 1').get();

    repository = DriftMusicSourceRepository(database.musicSourcesDao);
  });

  tearDown(() async {
    await database.close();

    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<void> addTestSource({
    String sourceId = 'source-1',
    String uri = 'file:///music',
    String displayName = 'Music folder',
    MusicSourceType sourceType = MusicSourceType.folder,
    MusicSourceAccessStatus accessStatus = MusicSourceAccessStatus.available,
    bool isEnabled = true,
    String? platformAccessDataJson,
  }) {
    return repository.addSource(
      sourceId: sourceId,
      sourceUri: uri,
      normalizedSourceUri: uri,
      displayName: displayName,
      sourceType: sourceType,
      accessStatus: accessStatus,
      addedAt: 1000,
      isEnabled: isEnabled,
      platformAccessDataJson: platformAccessDataJson,
    );
  }

  test('adds and retrieves a folder source', () async {
    await addTestSource();

    final source = await repository.getById('source-1');

    expect(source, isNotNull);
    expect(source!.sourceId, 'source-1');
    expect(source.sourceUri, 'file:///music');
    expect(source.normalizedSourceUri, 'file:///music');
    expect(source.displayName, 'Music folder');
    expect(source.sourceType, MusicSourceType.folder);
    expect(source.accessStatus, MusicSourceAccessStatus.available);
    expect(source.isEnabled, isTrue);
    expect(source.isDeleted, isFalse);
    expect(source.addedAt, 1000);
    expect(source.deletedAt, isNull);
  });

  test('adds a single-file source', () async {
    await addTestSource(
      uri: 'file:///music/track.flac',
      displayName: 'Track',
      sourceType: MusicSourceType.singleFile,
    );

    final source = await repository.getById('source-1');

    expect(source, isNotNull);
    expect(source!.sourceType, MusicSourceType.singleFile);
  });

  test('stores platform access data', () async {
    const accessData = '{"permission":"persisted"}';

    await addTestSource(platformAccessDataJson: accessData);

    final source = await repository.getById('source-1');

    expect(source!.platformAccessDataJson, accessData);
  });

  test('updates source location and access data atomically', () async {
    const accessData = '{"permission":"old"}';
    await addTestSource(platformAccessDataJson: accessData);

    final updated = await repository.updateSourceLocationAndAccessData(
      sourceId: 'source-1',
      sourceUri: 'content://provider/tree/new',
      normalizedSourceUri: 'content://provider/tree/new',
      displayName: 'Renamed music folder',
      accessStatus: MusicSourceAccessStatus.permissionDenied,
      platformAccessDataJson: '{"permission":"new"}',
    );

    final source = await repository.getById('source-1');

    expect(updated, isTrue);
    expect(source, isNotNull);
    expect(source!.sourceId, 'source-1');
    expect(source.sourceUri, 'content://provider/tree/new');
    expect(source.normalizedSourceUri, 'content://provider/tree/new');
    expect(source.platformAccessDataJson, '{"permission":"new"}');
    expect(source.displayName, 'Renamed music folder');
    expect(source.sourceType, MusicSourceType.folder);
    expect(source.accessStatus, MusicSourceAccessStatus.permissionDenied);
    expect(source.isEnabled, isTrue);
    expect(source.addedAt, 1000);
    expect(source.deletedAt, isNull);
  });

  test(
    'explicit null clears platform access data while updating location',
    () async {
      await addTestSource(platformAccessDataJson: '{"permission":"persisted"}');

      final updated = await repository.updateSourceLocationAndAccessData(
        sourceId: 'source-1',
        sourceUri: 'file:///new-music',
        normalizedSourceUri: 'file:///new-music',
        displayName: 'New music folder',
        accessStatus: MusicSourceAccessStatus.available,
        platformAccessDataJson: null,
      );

      final source = await repository.getById('source-1');

      expect(updated, isTrue);
      expect(source!.sourceUri, 'file:///new-music');
      expect(source.normalizedSourceUri, 'file:///new-music');
      expect(source.displayName, 'New music folder');
      expect(source.platformAccessDataJson, isNull);
    },
  );

  test('location update returns false for a missing source', () async {
    final updated = await repository.updateSourceLocationAndAccessData(
      sourceId: 'missing-source',
      sourceUri: 'file:///new-music',
      normalizedSourceUri: 'file:///new-music',
      displayName: 'New music folder',
      accessStatus: MusicSourceAccessStatus.available,
      platformAccessDataJson: null,
    );

    expect(updated, isFalse);
  });

  test('location update does not modify a soft-deleted source', () async {
    await addTestSource(platformAccessDataJson: '{"permission":"keep"}');
    await repository.softDelete(sourceId: 'source-1', deletedAt: 3000);

    final updated = await repository.updateSourceLocationAndAccessData(
      sourceId: 'source-1',
      sourceUri: 'file:///should-not-update',
      normalizedSourceUri: 'file:///should-not-update',
      displayName: 'Should not update',
      accessStatus: MusicSourceAccessStatus.available,
      platformAccessDataJson: null,
    );

    final source = await repository.getById('source-1');

    expect(updated, isFalse);
    expect(source!.sourceUri, 'file:///music');
    expect(source.normalizedSourceUri, 'file:///music');
    expect(source.platformAccessDataJson, '{"permission":"keep"}');
    expect(source.deletedAt, 3000);
  });

  test('returns null for a nonexistent source', () async {
    final source = await repository.getById('missing-source');

    expect(source, isNull);
  });

  test('returns only active sources ordered by display name', () async {
    await addTestSource(
      sourceId: 'source-b',
      uri: 'file:///music/b',
      displayName: 'B Music',
    );

    await addTestSource(
      sourceId: 'source-a',
      uri: 'file:///music/a',
      displayName: 'A Music',
    );

    await addTestSource(
      sourceId: 'source-deleted',
      uri: 'file:///music/deleted',
      displayName: 'Deleted Music',
    );

    await repository.softDelete(sourceId: 'source-deleted', deletedAt: 2000);

    final sources = await repository.getActiveSources();

    expect(sources.map((source) => source.displayName).toList(), [
      'A Music',
      'B Music',
    ]);
  });

  test('updates access status', () async {
    await addTestSource();

    final updated = await repository.updateAccessStatus(
      sourceId: 'source-1',
      accessStatus: MusicSourceAccessStatus.permissionDenied,
    );

    final source = await repository.getById('source-1');

    expect(updated, isTrue);
    expect(source!.accessStatus, MusicSourceAccessStatus.permissionDenied);
  });

  test('supports all access statuses', () async {
    await addTestSource();

    await repository.updateAccessStatus(
      sourceId: 'source-1',
      accessStatus: MusicSourceAccessStatus.unavailable,
    );

    var source = await repository.getById('source-1');
    expect(source!.accessStatus, MusicSourceAccessStatus.unavailable);

    await repository.updateAccessStatus(
      sourceId: 'source-1',
      accessStatus: MusicSourceAccessStatus.available,
    );

    source = await repository.getById('source-1');
    expect(source!.accessStatus, MusicSourceAccessStatus.available);
  });

  test('enables and disables an active source', () async {
    await addTestSource();

    final disabled = await repository.setEnabled(
      sourceId: 'source-1',
      enabled: false,
    );

    var source = await repository.getById('source-1');

    expect(disabled, isTrue);
    expect(source!.isEnabled, isFalse);

    final enabled = await repository.setEnabled(
      sourceId: 'source-1',
      enabled: true,
    );

    source = await repository.getById('source-1');

    expect(enabled, isTrue);
    expect(source!.isEnabled, isTrue);
  });

  test('soft-deletes a source without physically removing it', () async {
    await addTestSource();

    final deleted = await repository.softDelete(
      sourceId: 'source-1',
      deletedAt: 3000,
    );

    final source = await repository.getById('source-1');
    final activeSources = await repository.getActiveSources();

    expect(deleted, isTrue);
    expect(source, isNotNull);
    expect(source!.deletedAt, 3000);
    expect(source.isDeleted, isTrue);
    expect(activeSources, isEmpty);
  });

  test('does not update a soft-deleted source', () async {
    await addTestSource();

    await repository.softDelete(sourceId: 'source-1', deletedAt: 3000);

    final updated = await repository.setEnabled(
      sourceId: 'source-1',
      enabled: false,
    );

    expect(updated, isFalse);
  });

  test('returns false when updating a nonexistent source', () async {
    final updated = await repository.updateAccessStatus(
      sourceId: 'missing-source',
      accessStatus: MusicSourceAccessStatus.unavailable,
    );

    expect(updated, isFalse);
  });

  test('throws a domain conflict when adding an active URI twice', () async {
    await addTestSource();

    await expectLater(
      addTestSource(sourceId: 'source-2', displayName: 'Another folder'),
      throwsA(
        isA<MusicSourceUriConflictException>().having(
          (error) => error.normalizedSourceUri,
          'normalizedSourceUri',
          'file:///music',
        ),
      ),
    );
  });

  test(
    'throws a domain conflict when updating to another active URI',
    () async {
      await addTestSource();
      await addTestSource(
        sourceId: 'source-2',
        uri: 'file:///other-music',
        displayName: 'Other music',
      );

      await expectLater(
        repository.updateSourceLocationAndAccessData(
          sourceId: 'source-1',
          sourceUri: 'file:///other-music',
          normalizedSourceUri: 'file:///other-music',
          displayName: 'Conflicting folder',
          accessStatus: MusicSourceAccessStatus.available,
          platformAccessDataJson: null,
        ),
        throwsA(isA<MusicSourceUriConflictException>()),
      );

      final original = await repository.getById('source-1');
      expect(original!.sourceUri, 'file:///music');
      expect(original.displayName, 'Music folder');
    },
  );

  test('does not map a duplicate source ID to a URI conflict', () async {
    await addTestSource();

    await expectLater(
      addTestSource(uri: 'file:///different-location'),
      throwsA(isNot(isA<MusicSourceUriConflictException>())),
    );
  });

  test('allows re-adding a soft-deleted source URI', () async {
    await addTestSource();

    await repository.softDelete(sourceId: 'source-1', deletedAt: 3000);

    await addTestSource(
      sourceId: 'source-2',
      uri: 'file:///music',
      displayName: 'Music folder again',
    );

    final sources = await repository.getActiveSources();

    expect(sources, hasLength(1));
    expect(sources.single.sourceId, 'source-2');
  });
}
