import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/daos/audio_file_registration_dao.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/models/audio_file_registration_request.dart';
import 'package:local_music_player/core/database/models/audio_file_registration_result.dart';
import 'package:local_music_player/core/database/models/audio_file_technical_snapshot.dart';
import 'package:local_music_player/core/database/models/source_audio_file_record.dart';
import 'package:local_music_player/core/database/repositories/drift_audio_file_registration_repository.dart';
import 'package:local_music_player/core/database/repositories/drift_source_audio_files_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late DriftSourceAudioFilesRepository repository;
  late DriftAudioFileRegistrationRepository registrationRepository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_source_audio_file_scan_state_test_',
    );
    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );
    await database.customSelect('SELECT 1').get();
    repository = DriftSourceAudioFilesRepository(database.sourceAudioFilesDao);
    registrationRepository = DriftAudioFileRegistrationRepository(
      AudioFileRegistrationDao(database),
    );
  });

  tearDown(() async {
    await database.close();
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<void> createSource({
    String sourceId = 'source-1',
    String uri = 'file:///music',
  }) {
    return database.musicSourcesDao.addSource(
      sourceId: sourceId,
      sourceUri: uri,
      normalizedSourceUri: uri,
      displayName: sourceId,
      sourceType: 'folder',
      accessStatus: 'available',
      addedAt: 1000,
    );
  }

  Future<void> createAudioFile() {
    return database.audioFilesDao.createAudioFile(
      audioFileId: 'audio-file-1',
      createdAt: 1000,
      updatedAt: 1000,
      fileSize: 123456,
      modifiedAt: 1700000000000,
    );
  }

  Future<void> createLocation({
    String locationId = 'location-1',
    String uri = 'file:///music/track.flac',
  }) {
    return database.audioFileLocationsDao.addInitialLocation(
      locationId: locationId,
      audioFileId: 'audio-file-1',
      locationUri: uri,
      normalizedUri: uri,
      validFrom: 1500,
    );
  }

  Future<void> createRunningScan({
    String scanId = 'scan-1',
    String sourceId = 'source-1',
  }) async {
    await database.sourceScanDao.createScanRun(
      scanId: scanId,
      sourceId: sourceId,
      scanType: 'full',
      createdAt: 2000,
    );
    await database.sourceScanDao.markStarted(scanId: scanId, startedAt: 2100);
  }

  Future<void> createRecordedAssociation() async {
    await createSource();
    await createRunningScan();
    final result = await registrationRepository.registerFile(
      AudioFileRegistrationRequest(
        audioFileId: 'audio-file-1',
        sourceId: 'source-1',
        scanId: 'scan-1',
        locationUri: 'file:///music/track.flac',
        normalizedUri: 'file:///music/track.flac',
        expectedCurrentLocationId: null,
        newLocationId: 'location-1',
        relativePath: 'track.flac',
        observedAt: 2500,
        updatedAt: 2500,
        technicalSnapshot: const AudioFileTechnicalSnapshot(
          fileSize: 123456,
          modifiedAt: 1700000000000,
          format: 'flac',
          codec: 'flac',
          durationMs: null,
          bitrate: null,
          sampleRate: null,
          channels: null,
          bitDepth: null,
        ),
        metadataSnapshot: null,
        processingCompleted: true,
      ),
    );
    expect(result, isA<AudioFileRegistrationSuccess>());
  }

  test('returns durable scan marker and current file signature', () async {
    await createRecordedAssociation();

    final state = await repository.getScanStateForLocation(
      sourceId: 'source-1',
      normalizedUri: 'file:///music/track.flac',
    );

    expect(state, isNotNull);
    expect(state!.sourceId, 'source-1');
    expect(state.audioFileId, 'audio-file-1');
    expect(state.locationId, 'location-1');
    expect(state.lastScanId, 'scan-1');
    expect(state.fileSize, 123456);
    expect(state.modifiedAt, 1700000000000);
  });

  test('returns null when the source has no association for the URI', () async {
    await createSource();
    await createAudioFile();
    await createLocation();

    final state = await repository.getScanStateForLocation(
      sourceId: 'source-1',
      normalizedUri: 'file:///music/track.flac',
    );

    expect(state, isNull);
  });

  test('does not return another source association', () async {
    await createRecordedAssociation();
    await createSource(sourceId: 'source-2', uri: 'file:///backup');

    final state = await repository.getScanStateForLocation(
      sourceId: 'source-2',
      normalizedUri: 'file:///music/track.flac',
    );

    expect(state, isNull);
  });

  test(
    'does not return an association attached to a historical location',
    () async {
      await createRecordedAssociation();

      await database.audioFileLocationsDao.moveToNewLocation(
        locationId: 'location-2',
        audioFileId: 'audio-file-1',
        locationUri: 'file:///music/renamed.flac',
        normalizedUri: 'file:///music/renamed.flac',
        movedAt: 3000,
      );

      final oldState = await repository.getScanStateForLocation(
        sourceId: 'source-1',
        normalizedUri: 'file:///music/track.flac',
      );
      final newState = await repository.getScanStateForLocation(
        sourceId: 'source-1',
        normalizedUri: 'file:///music/renamed.flac',
      );

      expect(oldState, isNull);
      expect(newState, isNull);
    },
  );

  test('maps the schema-supported unknown presence status', () async {
    await createRecordedAssociation();

    await (database.update(
      database.sourceAudioFiles,
    )..where((row) => row.sourceId.equals('source-1'))).write(
      const SourceAudioFilesCompanion(presenceStatus: Value('unknown')),
    );

    final associations = await repository.getForSource('source-1');

    expect(
      associations.single.presenceStatus,
      SourceAudioFilePresenceStatus.unknown,
    );
    expect(associations.single.isPresent, isFalse);
  });
}
