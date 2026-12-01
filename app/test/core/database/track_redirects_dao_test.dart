import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_track_redirects_dao_test_',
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

  Future<void> createTrack({required String trackId, int createdAt = 1000}) {
    return database.tracksDao.createTrack(
      trackId: trackId,
      createdAt: createdAt,
    );
  }

  Future<void> createRedirect({
    String oldTrackId = 'old-track',
    String canonicalTrackId = 'canonical-track',
    int mergedAt = 2000,
    String? reason,
  }) {
    return database.trackRedirectsDao.createRedirect(
      oldTrackId: oldTrackId,
      canonicalTrackId: canonicalTrackId,
      mergedAt: mergedAt,
      reason: reason,
    );
  }

  test('creates and retrieves a redirect', () async {
    await createTrack(trackId: 'old-track');
    await createTrack(trackId: 'canonical-track');

    await createRedirect(reason: 'Duplicate recording');

    final redirect = await database.trackRedirectsDao.getByOldTrackId(
      'old-track',
    );

    expect(redirect, isNotNull);
    expect(redirect!.oldTrackId, 'old-track');
    expect(redirect.canonicalTrackId, 'canonical-track');
    expect(redirect.mergedAt, 2000);
    expect(redirect.reason, 'Duplicate recording');
  });

  test('creates a redirect without a reason', () async {
    await createTrack(trackId: 'old-track');
    await createTrack(trackId: 'canonical-track');

    await createRedirect();

    final redirect = await database.trackRedirectsDao.getByOldTrackId(
      'old-track',
    );

    expect(redirect, isNotNull);
    expect(redirect!.reason, isNull);
  });

  test('returns null when no redirect exists for an old Track ID', () async {
    final redirect = await database.trackRedirectsDao.getByOldTrackId(
      'missing-track',
    );

    expect(redirect, isNull);
  });

  test(
    'returns redirects for a canonical Track in deterministic order',
    () async {
      await createTrack(trackId: 'old-track-1');
      await createTrack(trackId: 'old-track-2');
      await createTrack(trackId: 'old-track-3');
      await createTrack(trackId: 'canonical-track');

      await createRedirect(oldTrackId: 'old-track-2', mergedAt: 3000);
      await createRedirect(oldTrackId: 'old-track-1', mergedAt: 2000);
      await createRedirect(oldTrackId: 'old-track-3', mergedAt: 3000);

      final redirects = await database.trackRedirectsDao.getByCanonicalTrackId(
        'canonical-track',
      );

      expect(redirects.map((redirect) => redirect.oldTrackId).toList(), [
        'old-track-1',
        'old-track-2',
        'old-track-3',
      ]);
    },
  );

  test('does not return redirects for another canonical Track', () async {
    await createTrack(trackId: 'old-track-1');
    await createTrack(trackId: 'old-track-2');
    await createTrack(trackId: 'canonical-track-1');
    await createTrack(trackId: 'canonical-track-2');

    await createRedirect(
      oldTrackId: 'old-track-1',
      canonicalTrackId: 'canonical-track-1',
    );
    await createRedirect(
      oldTrackId: 'old-track-2',
      canonicalTrackId: 'canonical-track-2',
    );

    final redirects = await database.trackRedirectsDao.getByCanonicalTrackId(
      'canonical-track-1',
    );

    expect(redirects, hasLength(1));
    expect(redirects.single.oldTrackId, 'old-track-1');
  });

  test('returns all redirects in deterministic order', () async {
    await createTrack(trackId: 'old-track-1');
    await createTrack(trackId: 'old-track-2');
    await createTrack(trackId: 'old-track-3');
    await createTrack(trackId: 'canonical-track');

    await createRedirect(oldTrackId: 'old-track-2', mergedAt: 3000);
    await createRedirect(oldTrackId: 'old-track-1', mergedAt: 2000);
    await createRedirect(oldTrackId: 'old-track-3', mergedAt: 3000);

    final redirects = await database.trackRedirectsDao.getAll();

    expect(redirects.map((redirect) => redirect.oldTrackId).toList(), [
      'old-track-1',
      'old-track-2',
      'old-track-3',
    ]);
  });

  test('returns an empty list when no redirects exist', () async {
    final redirects = await database.trackRedirectsDao.getAll();

    expect(redirects, isEmpty);
  });

  test('rejects a duplicate old Track ID', () async {
    await createTrack(trackId: 'old-track');
    await createTrack(trackId: 'canonical-track');
    await createTrack(trackId: 'another-canonical-track');

    await createRedirect();

    await expectLater(
      createRedirect(canonicalTrackId: 'another-canonical-track'),
      throwsA(anything),
    );

    final redirects = await database.trackRedirectsDao.getAll();

    expect(redirects, hasLength(1));
    expect(redirects.single.canonicalTrackId, 'canonical-track');
  });

  test('rejects redirecting a Track to itself', () async {
    await createTrack(trackId: 'track-1');

    await expectLater(
      createRedirect(oldTrackId: 'track-1', canonicalTrackId: 'track-1'),
      throwsA(anything),
    );

    expect(await database.trackRedirectsDao.getAll(), isEmpty);
  });

  test('rejects a redirect for a missing old Track', () async {
    await createTrack(trackId: 'canonical-track');

    await expectLater(
      createRedirect(oldTrackId: 'missing-track'),
      throwsA(anything),
    );

    expect(await database.trackRedirectsDao.getAll(), isEmpty);
  });

  test('rejects a redirect to a missing canonical Track', () async {
    await createTrack(trackId: 'old-track');

    await expectLater(
      createRedirect(canonicalTrackId: 'missing-track'),
      throwsA(anything),
    );

    expect(await database.trackRedirectsDao.getAll(), isEmpty);
  });

  test('counts all redirects', () async {
    await createTrack(trackId: 'old-track-1');
    await createTrack(trackId: 'old-track-2');
    await createTrack(trackId: 'canonical-track');

    expect(await database.trackRedirectsDao.countAll(), 0);

    await createRedirect(oldTrackId: 'old-track-1');
    await createRedirect(oldTrackId: 'old-track-2');

    expect(await database.trackRedirectsDao.countAll(), 2);
  });
}
