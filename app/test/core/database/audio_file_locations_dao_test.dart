import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_audio_file_locations_test_',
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

  Future<void> createAudioFile({String audioFileId = 'audio-file-1'}) {
    return database.audioFilesDao.createAudioFile(
      audioFileId: audioFileId,
      createdAt: 1000,
      updatedAt: 1000,
    );
  }

  Future<void> addInitialLocation({
    String locationId = 'location-1',
    String audioFileId = 'audio-file-1',
    String locationUri = 'file:///music/track.flac',
    String normalizedUri = 'file:///music/track.flac',
    int validFrom = 2000,
  }) {
    return database.audioFileLocationsDao.addInitialLocation(
      locationId: locationId,
      audioFileId: audioFileId,
      locationUri: locationUri,
      normalizedUri: normalizedUri,
      validFrom: validFrom,
    );
  }

  test('adds an initial current location', () async {
    await createAudioFile();

    await addInitialLocation();

    final location = await database.audioFileLocationsDao.getCurrentLocation(
      'audio-file-1',
    );

    expect(location, isNotNull);
    expect(location!.locationId, 'location-1');
    expect(location.audioFileId, 'audio-file-1');
    expect(location.locationUri, 'file:///music/track.flac');
    expect(location.normalizedUri, 'file:///music/track.flac');
    expect(location.isCurrent, 1);
    expect(location.validFrom, 2000);
    expect(location.validTo, isNull);
  });

  test('returns null when no current location exists', () async {
    await createAudioFile();

    final location = await database.audioFileLocationsDao.getCurrentLocation(
      'audio-file-1',
    );

    expect(location, isNull);
  });

  test('preserves location history when moving a file', () async {
    await createAudioFile();
    await addInitialLocation();

    await database.audioFileLocationsDao.moveToNewLocation(
      locationId: 'location-2',
      audioFileId: 'audio-file-1',
      locationUri: 'file:///music/archive/track.flac',
      normalizedUri: 'file:///music/archive/track.flac',
      movedAt: 3000,
    );

    final current = await database.audioFileLocationsDao.getCurrentLocation(
      'audio-file-1',
    );

    final history = await database.audioFileLocationsDao.getLocationHistory(
      'audio-file-1',
    );

    expect(current, isNotNull);
    expect(current!.locationId, 'location-2');
    expect(current.isCurrent, 1);
    expect(current.validFrom, 3000);
    expect(current.validTo, isNull);

    expect(history, hasLength(2));

    expect(history[0].locationId, 'location-1');
    expect(history[0].isCurrent, 0);
    expect(history[0].validFrom, 2000);
    expect(history[0].validTo, 3000);

    expect(history[1].locationId, 'location-2');
    expect(history[1].isCurrent, 1);
    expect(history[1].validFrom, 3000);
    expect(history[1].validTo, isNull);
  });

  test(
    'does not allow two current locations for one Audio File Object',
    () async {
      await createAudioFile();
      await addInitialLocation();

      await expectLater(
        addInitialLocation(
          locationId: 'location-2',
          locationUri: 'file:///music/another.flac',
          normalizedUri: 'file:///music/another.flac',
        ),
        throwsA(isA<StateError>()),
      );

      final history = await database.audioFileLocationsDao.getLocationHistory(
        'audio-file-1',
      );

      expect(history, hasLength(1));
      expect(history.single.isCurrent, 1);
    },
  );

  test(
    'does not allow the same normalized URI for two current locations',
    () async {
      await createAudioFile();
      await createAudioFile(audioFileId: 'audio-file-2');

      await addInitialLocation();

      await expectLater(
        database.audioFileLocationsDao.addInitialLocation(
          locationId: 'location-2',
          audioFileId: 'audio-file-2',
          locationUri: 'file:///music/track.flac',
          normalizedUri: 'file:///music/track.flac',
          validFrom: 2000,
        ),
        throwsA(anything),
      );

      final secondHistory = await database.audioFileLocationsDao
          .getLocationHistory('audio-file-2');

      expect(secondHistory, isEmpty);
    },
  );

  test('does not move a file without a current location', () async {
    await createAudioFile();

    await expectLater(
      database.audioFileLocationsDao.moveToNewLocation(
        locationId: 'location-2',
        audioFileId: 'audio-file-1',
        locationUri: 'file:///music/new/track.flac',
        normalizedUri: 'file:///music/new/track.flac',
        movedAt: 3000,
      ),
      throwsA(isA<StateError>()),
    );

    final history = await database.audioFileLocationsDao.getLocationHistory(
      'audio-file-1',
    );

    expect(history, isEmpty);
  });

  test('rejects a move earlier than the current location start', () async {
    await createAudioFile();
    await addInitialLocation(validFrom: 2000);

    await expectLater(
      database.audioFileLocationsDao.moveToNewLocation(
        locationId: 'location-2',
        audioFileId: 'audio-file-1',
        locationUri: 'file:///music/new/track.flac',
        normalizedUri: 'file:///music/new/track.flac',
        movedAt: 1500,
      ),
      throwsArgumentError,
    );

    final history = await database.audioFileLocationsDao.getLocationHistory(
      'audio-file-1',
    );

    expect(history, hasLength(1));
    expect(history.single.isCurrent, 1);
    expect(history.single.validTo, isNull);
  });

  test('rejects a move to the same normalized URI', () async {
    await createAudioFile();
    await addInitialLocation();

    await expectLater(
      database.audioFileLocationsDao.moveToNewLocation(
        locationId: 'location-2',
        audioFileId: 'audio-file-1',
        locationUri: 'file:///music/track.flac',
        normalizedUri: 'file:///music/track.flac',
        movedAt: 3000,
      ),
      throwsArgumentError,
    );

    final history = await database.audioFileLocationsDao.getLocationHistory(
      'audio-file-1',
    );

    expect(history, hasLength(1));
    expect(history.single.isCurrent, 1);
  });

  test('returns location history in chronological order', () async {
    await createAudioFile();
    await addInitialLocation();

    await database.audioFileLocationsDao.moveToNewLocation(
      locationId: 'location-2',
      audioFileId: 'audio-file-1',
      locationUri: 'file:///music/second/track.flac',
      normalizedUri: 'file:///music/second/track.flac',
      movedAt: 3000,
    );

    await database.audioFileLocationsDao.moveToNewLocation(
      locationId: 'location-3',
      audioFileId: 'audio-file-1',
      locationUri: 'file:///music/third/track.flac',
      normalizedUri: 'file:///music/third/track.flac',
      movedAt: 4000,
    );

    final history = await database.audioFileLocationsDao.getLocationHistory(
      'audio-file-1',
    );

    expect(history.map((location) => location.locationId).toList(), [
      'location-1',
      'location-2',
      'location-3',
    ]);

    expect(history.where((location) => location.isCurrent == 1), hasLength(1));
    expect(history.last.isCurrent, 1);
  });

  test('rolls back a move when inserting the new location fails', () async {
    await createAudioFile();
    await addInitialLocation();

    await expectLater(
      database.audioFileLocationsDao.moveToNewLocation(
        // This ID already exists, so the insert must fail.
        locationId: 'location-1',
        audioFileId: 'audio-file-1',
        locationUri: 'file:///music/new/track.flac',
        normalizedUri: 'file:///music/new/track.flac',
        movedAt: 3000,
      ),
      throwsA(anything),
    );

    final current = await database.audioFileLocationsDao.getCurrentLocation(
      'audio-file-1',
    );

    final history = await database.audioFileLocationsDao.getLocationHistory(
      'audio-file-1',
    );

    expect(current, isNotNull);
    expect(current!.locationId, 'location-1');
    expect(current.isCurrent, 1);
    expect(current.validTo, isNull);

    expect(history, hasLength(1));
    expect(history.single.locationId, 'location-1');
    expect(history.single.isCurrent, 1);
    expect(history.single.validTo, isNull);
  });

  test('does not add a location for a nonexistent Audio File', () async {
    await expectLater(
      addInitialLocation(audioFileId: 'missing-audio-file'),
      throwsA(anything),
    );

    final history = await database.audioFileLocationsDao.getLocationHistory(
      'missing-audio-file',
    );

    expect(history, isEmpty);
  });
}
