import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/models/audio_file_location_record.dart';
import 'package:local_music_player/core/database/repositories/drift_audio_file_location_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late DriftAudioFileLocationRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_audio_file_location_lookup_test_',
    );
    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );
    await database.customSelect('SELECT 1').get();
    repository = DriftAudioFileLocationRepository(
      database.audioFileLocationsDao,
    );
  });

  tearDown(() async {
    await database.close();
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<void> createAudioFile() {
    return database.audioFilesDao.createAudioFile(
      audioFileId: 'audio-file-1',
      createdAt: 1000,
      updatedAt: 1000,
    );
  }

  Future<void> addInitialLocation() {
    return repository.addInitialLocation(
      locationId: 'location-1',
      audioFileId: 'audio-file-1',
      locationUri: 'file:///music/track.flac',
      normalizedUri: 'file:///music/track.flac',
      validFrom: 2000,
    );
  }

  test('finds a current location by normalized URI', () async {
    await createAudioFile();
    await addInitialLocation();

    final location = await repository.getCurrentLocationByNormalizedUri(
      'file:///music/track.flac',
    );

    expect(location, isNotNull);
    expect(location!.locationId, 'location-1');
    expect(location.audioFileId, 'audio-file-1');
    expect(location.status, AudioFileLocationStatus.current);
    expect(location.isCurrent, isTrue);
  });

  test('returns null when no current location has the URI', () async {
    final location = await repository.getCurrentLocationByNormalizedUri(
      'file:///music/missing.flac',
    );

    expect(location, isNull);
  });

  test('does not return a historical location', () async {
    await createAudioFile();
    await addInitialLocation();

    await repository.moveToNewLocation(
      locationId: 'location-2',
      audioFileId: 'audio-file-1',
      locationUri: 'file:///music/new-track.flac',
      normalizedUri: 'file:///music/new-track.flac',
      movedAt: 3000,
    );

    final oldLocation = await repository.getCurrentLocationByNormalizedUri(
      'file:///music/track.flac',
    );
    final currentLocation = await repository.getCurrentLocationByNormalizedUri(
      'file:///music/new-track.flac',
    );

    expect(oldLocation, isNull);
    expect(currentLocation, isNotNull);
    expect(currentLocation!.locationId, 'location-2');
    expect(currentLocation.isCurrent, isTrue);
  });
}
