import 'dart:io';


import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/daos/audio_file_registration_dao.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/models/audio_file_metadata_snapshot.dart';
import 'package:local_music_player/core/database/models/audio_file_registration_request.dart';
import 'package:local_music_player/core/database/models/audio_file_registration_result.dart';
import 'package:local_music_player/core/database/models/audio_file_technical_snapshot.dart';
import 'package:local_music_player/core/database/repositories/drift_audio_file_registration_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late DriftAudioFileRegistrationRepository repository;

  Future<void> createRunningScan({
    String scanId = 'scan-1',
    String sourceId = 'source-1',
    String scanType = 'full',
  }) async {
    await database.sourceScanDao.createScanRun(
      scanId: scanId,
      sourceId: sourceId,
      scanType: scanType,
      createdAt: 2000,
    );
    await database.sourceScanDao.markStarted(scanId: scanId, startedAt: 2100);
  }

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_audio_file_registration_test_',
    );
    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );
    await database.customSelect('SELECT 1').get();
    repository = DriftAudioFileRegistrationRepository(
      AudioFileRegistrationDao(database),
    );

    await database.musicSourcesDao.addSource(
      sourceId: 'source-1',
      sourceUri: 'file:///music',
      normalizedSourceUri: 'file:///music',
      displayName: 'Music',
      sourceType: 'folder',
      accessStatus: 'available',
      addedAt: 1000,
    );
    await createRunningScan();
  });

  tearDown(() async {
    await database.close();
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  AudioFileRegistrationRequest request({
    String audioFileId = 'audio-1',
    String sourceId = 'source-1',
    String scanId = 'scan-1',
    String locationUri = 'file:///music/track.flac',
    String normalizedUri = 'file:///music/track.flac',
    String? expectedCurrentLocationId,
    String? newLocationId = 'location-1',
    String? relativePath = 'track.flac',
    int observedAt = 2500,
    int updatedAt = 2600,
    AudioFileMetadataSnapshot? metadataSnapshot,
    bool processingCompleted = true,
    AudioFileTechnicalSnapshot? technicalSnapshot,
    String? trackId,
    bool createTrack = false,
  }) {
    return AudioFileRegistrationRequest(
      audioFileId: audioFileId,
      sourceId: sourceId,
      scanId: scanId,
      locationUri: locationUri,
      normalizedUri: normalizedUri,
      expectedCurrentLocationId: expectedCurrentLocationId,
      newLocationId: newLocationId,
      relativePath: relativePath,
      observedAt: observedAt,
      updatedAt: updatedAt,
      technicalSnapshot:
          technicalSnapshot ??
          const AudioFileTechnicalSnapshot(
            fileSize: 4096,
            modifiedAt: 2400,
            format: 'flac',
            codec: 'flac',
            durationMs: 180000,
            bitrate: 900000,
            sampleRate: 44100,
            channels: 2,
            bitDepth: 16,
          ),
      metadataSnapshot: metadataSnapshot,
      processingCompleted: processingCompleted,
      trackId: trackId,
      createTrack: createTrack,
    );
  }

  test(
    'creates Audio File, Location, association and checkpoint atomically',
    () async {
      final result = await repository.registerFile(request());

      expect(result, isA<AudioFileRegistrationSuccess>());
      final success = result as AudioFileRegistrationSuccess;
      expect(success.audioFileCreated, isTrue);
      expect(
        success.locationAction,
        AudioFileRegistrationLocationAction.created,
      );
      expect(success.associationCreated, isTrue);
      expect(success.checkpoint, AudioFileRegistrationCheckpoint.recorded);

      final audioFile = await database.audioFilesDao.getById('audio-1');
      expect(audioFile, isNotNull);
      expect(audioFile!.fileSize, 4096);
      expect(audioFile.createdAt, 2500);

      final location = await database.audioFileLocationsDao.getCurrentLocation(
        'audio-1',
      );
      expect(location?.locationId, 'location-1');

      final associations = await database.sourceAudioFilesDao.getForSource(
        'source-1',
      );
      expect(associations, hasLength(1));
      expect(associations.single.lastScanId, 'scan-1');
      expect(associations.single.presenceStatus, 'present');
    },
  );

  test('creates Track, assigns Audio File and applies Track metadata atomically', () async {
    final result = await repository.registerFile(request(
      trackId: 'track-created', createTrack: true,
      metadataSnapshot: const AudioFileMetadataSnapshot(
        title: 'Atomic title', artist: 'Artist', album: 'Album',
        trackNumber: 1, trackTotal: 10, year: 2024,
        extraMetadataJson: null, readAt: 2500,
      ),
    ));
    expect(result, isA<AudioFileRegistrationSuccess>());
    expect(await database.tracksDao.getById('track-created'), isNotNull);
    expect((await database.audioFilesDao.getById('audio-1'))?.trackId, 'track-created');
    final metadata = await database.trackMetadataDao.getByTrackId('track-created');
    expect(metadata?.title, 'Atomic title');
    expect(metadata?.titleOrigin, 'embedded');
    expect(metadata?.titleSourceAudioFileId, 'audio-1');
    expect(metadata?.year, 2024);
    expect(metadata?.yearOrigin, 'embedded');
    expect(metadata?.yearSourceAudioFileId, 'audio-1');
    expect((await database.sourceAudioFilesDao.getForSource('source-1')).single.lastScanId, 'scan-1');
  });

  test('preserves an existing Track assignment and user metadata on re-scan', () async {
    await repository.registerFile(request(
      trackId: 'track-preserved',
      createTrack: true,
      metadataSnapshot: const AudioFileMetadataSnapshot(
        title: 'Embedded title', artist: null, album: null,
        trackNumber: null, trackTotal: null, year: 2020,
        extraMetadataJson: null, readAt: 2500,
      ),
    ));
    await database.trackMetadataDao.replaceUserMetadata(
      trackId: 'track-preserved',
      updatedAt: 2700,
      title: 'User title',
    );

    final result = await repository.registerFile(request(
      expectedCurrentLocationId: 'location-1',
      newLocationId: null,
      observedAt: 3500,
      updatedAt: 3600,
      trackId: 'track-preserved',
      metadataSnapshot: const AudioFileMetadataSnapshot(
        title: 'Changed embedded title', artist: null, album: null,
        trackNumber: null, trackTotal: null, year: 2025,
        extraMetadataJson: null, readAt: 3500,
      ),
    ));

    expect(result, isA<AudioFileRegistrationSuccess>());
    expect((await database.audioFilesDao.getById('audio-1'))?.trackId, 'track-preserved');
    final metadata = await database.trackMetadataDao.getByTrackId('track-preserved');
    expect(metadata?.title, 'User title');
    expect(metadata?.titleOrigin, 'user');
    expect(metadata?.year, 2025);
    expect(metadata?.yearOrigin, 'embedded');
  });

  test('rejects a Track ID collision without creating an Audio File', () async {
    await database.tracksDao.createTrack(trackId: 'track-existing', createdAt: 1);
    final result = await repository.registerFile(request(
      trackId: 'track-existing',
      createTrack: true,
    ));

    expect(result, isA<AudioFileRegistrationConflict>());
    expect(
      (result as AudioFileRegistrationConflict).reason,
      AudioFileRegistrationConflictReason.trackIdCollision,
    );
    expect(await database.audioFilesDao.getById('audio-1'), isNull);
    expect(await database.tracksDao.countAll(), 1);
  });

  test('incomplete processing does not create or assign a Track', () async {
    final result = await repository.registerFile(request(processingCompleted: false));
    expect(result, isA<AudioFileRegistrationSuccess>());
    expect(await database.tracksDao.countAll(), 0);
    expect((await database.audioFilesDao.getById('audio-1'))?.trackId, isNull);
    expect((await database.sourceAudioFilesDao.getForSource('source-1')).single.lastScanId, isNull);
  });

  test(
    'reuses unchanged Location and preserves Artwork fields on metadata update',
    () async {
      await repository.registerFile(
        request(
          metadataSnapshot: const AudioFileMetadataSnapshot(
            title: 'Old title',
            artist: 'Artist',
            album: 'Album',
            trackNumber: 1,
            trackTotal: 10,
            year: 2020,
            extraMetadataJson: null,
            readAt: 2500,
          ),
        ),
      );

      await database.customStatement('''
      INSERT INTO artwork_assets (
        artwork_asset_id, storage_path, mime_type, created_at
      ) VALUES ('art-1', 'artwork/art-1.jpg', 'image/jpeg', 2500)
    ''');
      await database.customStatement('''
      UPDATE audio_file_metadata
      SET artwork_asset_id = 'art-1',
          cover_mime_type = 'image/jpeg',
          cover_type = 'front'
      WHERE audio_file_id = 'audio-1'
    ''');

      final result = await repository.registerFile(
        request(
          expectedCurrentLocationId: 'location-1',
          newLocationId: null,
          observedAt: 3500,
          updatedAt: 3600,
          metadataSnapshot: const AudioFileMetadataSnapshot(
            title: 'New title',
            artist: 'Artist',
            album: 'Album',
            trackNumber: 1,
            trackTotal: 10,
            year: 2021,
            extraMetadataJson: null,
            readAt: 3500,
          ),
        ),
      );

      expect(result, isA<AudioFileRegistrationSuccess>());
      expect(
        (result as AudioFileRegistrationSuccess).locationAction,
        AudioFileRegistrationLocationAction.reused,
      );
      final metadata = await database.audioFileMetadataDao.getByAudioFileId(
        'audio-1',
      );
      expect(metadata?.title, 'New title');
      expect(metadata?.year, 2021);
      expect(metadata?.artworkAssetId, 'art-1');
      expect(metadata?.coverMimeType, 'image/jpeg');
      expect(metadata?.coverType, 'front');
    },
  );

  test(
    'preserves Track assignment, fingerprint and creation time on update',
    () async {
      await database.customStatement('''
      INSERT INTO tracks (track_id, created_at, updated_at, record_status)
      VALUES ('track-1', 900, 900, 'active')
    ''');
      await repository.registerFile(request());
      await database.customStatement('''
      UPDATE audio_files
      SET track_id = 'track-1',
          fingerprint_value = 'fingerprint',
          fingerprint_algorithm = 'test-algorithm',
          fingerprint_version = 'v1',
          fingerprinted_at = 2700
      WHERE audio_file_id = 'audio-1'
    ''');

      await repository.registerFile(
        request(
          expectedCurrentLocationId: 'location-1',
          newLocationId: null,
          observedAt: 3500,
          updatedAt: 3400,
          technicalSnapshot: const AudioFileTechnicalSnapshot(
            fileSize: 8192,
            modifiedAt: 3300,
            format: 'flac',
            codec: 'flac',
            durationMs: 181000,
            bitrate: 910000,
            sampleRate: 48000,
            channels: 2,
            bitDepth: 24,
          ),
        ),
      );

      final audioFile = await database.audioFilesDao.getById('audio-1');
      expect(audioFile?.trackId, 'track-1');
      expect(audioFile?.fingerprintValue, 'fingerprint');
      expect(audioFile?.fingerprintAlgorithm, 'test-algorithm');
      expect(audioFile?.fingerprintVersion, 'v1');
      expect(audioFile?.fingerprintedAt, 2700);
      expect(audioFile?.createdAt, 2500);
      expect(audioFile?.updatedAt, 3400);
      expect(audioFile?.fileSize, 8192);
    },
  );

  test(
    'rejects a normalized URI currently owned by another Audio File',
    () async {
      await repository.registerFile(request());

      final result = await repository.registerFile(
        request(audioFileId: 'audio-2', newLocationId: 'location-2'),
      );

      expect(result, isA<AudioFileRegistrationConflict>());
      expect(
        (result as AudioFileRegistrationConflict).reason,
        AudioFileRegistrationConflictReason
            .normalizedUriOwnedByAnotherAudioFile,
      );
      expect(await database.audioFilesDao.getById('audio-2'), isNull);
    },
  );

  test('moves Location while preserving its historical row', () async {
    await repository.registerFile(request());

    final result = await repository.registerFile(
      request(
        locationUri: 'file:///music/renamed.flac',
        normalizedUri: 'file:///music/renamed.flac',
        expectedCurrentLocationId: 'location-1',
        newLocationId: 'location-2',
        observedAt: 3500,
        updatedAt: 3600,
      ),
    );

    expect(result, isA<AudioFileRegistrationSuccess>());
    expect(
      (result as AudioFileRegistrationSuccess).locationAction,
      AudioFileRegistrationLocationAction.moved,
    );
    final history = await database.audioFileLocationsDao.getLocationHistory(
      'audio-1',
    );
    expect(history, hasLength(2));
    expect(history.first.locationId, 'location-1');
    expect(history.first.isCurrent, 0);
    expect(history.first.validTo, 3500);
    expect(history.last.locationId, 'location-2');
    expect(history.last.isCurrent, 1);
  });

  test('keeps independent associations for multiple Sources', () async {
    await repository.registerFile(request());
    await database.musicSourcesDao.addSource(
      sourceId: 'source-2',
      sourceUri: 'file:///backup',
      normalizedSourceUri: 'file:///backup',
      displayName: 'Backup',
      sourceType: 'folder',
      accessStatus: 'available',
      addedAt: 1000,
    );
    await createRunningScan(
      scanId: 'scan-2',
      sourceId: 'source-2',
      scanType: 'incremental',
    );

    final result = await repository.registerFile(
      request(
        sourceId: 'source-2',
        scanId: 'scan-2',
        expectedCurrentLocationId: 'location-1',
        newLocationId: null,
        observedAt: 2600,
        updatedAt: 2700,
      ),
    );

    expect(result, isA<AudioFileRegistrationSuccess>());
    final associations = await database.sourceAudioFilesDao.getForAudioFile(
      'audio-1',
    );
    expect(associations, hasLength(2));
    expect(associations.map((item) => item.sourceId).toSet(), {
      'source-1',
      'source-2',
    });
    expect(
      associations
          .singleWhere((item) => item.sourceId == 'source-1')
          .lastScanId,
      'scan-1',
    );
    expect(
      associations
          .singleWhere((item) => item.sourceId == 'source-2')
          .lastScanId,
      'scan-2',
    );
  });

  test('incomplete processing clears checkpoint but keeps observed association present', () async {
    await repository.registerFile(request());

    final result = await repository.registerFile(
      request(
        expectedCurrentLocationId: 'location-1',
        newLocationId: null,
        observedAt: 3500,
        updatedAt: 3600,
        processingCompleted: false,
      ),
    );

    expect(result, isA<AudioFileRegistrationSuccess>());
    expect(
      (result as AudioFileRegistrationSuccess).checkpoint,
      AudioFileRegistrationCheckpoint.cleared,
    );
    final association = (await database.sourceAudioFilesDao.getForSource(
      'source-1',
    )).single;
    expect(association.lastScanId, isNull);
    expect(association.presenceStatus, 'present');
    expect(association.lastSeenAt, 3500);
  });

  test(
    'Full Scan keeps a discovered association present when processing fails',
    () async {
      await repository.registerFile(request());

      // Model the Scanner's enumeration step before processing the file.
      // Full Scan reconciliation relies on this observation, even if the
      // subsequent metadata/registration processing fails.
      final discovered = await database.sourceAudioFilesDao.markDiscovered(
        scanId: 'scan-1',
        sourceId: 'source-1',
        normalizedUri: 'file:///music/track.flac',
        observedAt: 3500,
      );
      expect(discovered, 1);

      final failedProcessing = await repository.registerFile(
        request(
          expectedCurrentLocationId: 'location-1',
          newLocationId: null,
          observedAt: 3500,
          updatedAt: 3600,
          processingCompleted: false,
        ),
      );
      expect(failedProcessing, isA<AudioFileRegistrationSuccess>());

      final completed = await database.sourceScanDao.finishSuccessfulFullScan(
        scanId: 'scan-1',
        coverageComplete: true,
        finishedAt: 4000,
      );
      expect(completed, isTrue);

      final association = (await database.sourceAudioFilesDao.getForSource(
        'source-1',
      )).single;
      expect(association.presenceStatus, 'present');
      // last_scan_id remains the processing checkpoint, while last_seen_at
      // proves the file was discovered after this Full Scan started.
      expect(association.lastScanId, isNull);
      expect(association.lastSeenAt, 3500);
    },
  );

  test(
    'stale expected Location returns conflict without changing rows',
    () async {
      await repository.registerFile(request());

      final result = await repository.registerFile(
        request(
          expectedCurrentLocationId: 'stale-location',
          newLocationId: 'location-2',
          observedAt: 3500,
          updatedAt: 3600,
        ),
      );

      expect(result, isA<AudioFileRegistrationConflict>());
      expect(
        (result as AudioFileRegistrationConflict).reason,
        AudioFileRegistrationConflictReason.currentLocationChanged,
      );
      final history = await database.audioFileLocationsDao.getLocationHistory(
        'audio-1',
      );
      expect(history, hasLength(1));
      expect(history.single.locationId, 'location-1');
    },
  );

  test(
    'late metadata persistence failure rolls back every earlier write',
    () async {
      await database.customStatement('''
      CREATE TRIGGER reject_test_metadata
      BEFORE INSERT ON audio_file_metadata
      BEGIN
        SELECT RAISE(ABORT, 'forced metadata failure');
      END
    ''');

      final result = await repository.registerFile(
        request(
          trackId: 'track-rollback',
          createTrack: true,
          metadataSnapshot: const AudioFileMetadataSnapshot(
            title: 'Track',
            artist: null,
            album: null,
            trackNumber: null,
            trackTotal: null,
            year: null,
            extraMetadataJson: null,
            readAt: 2500,
          ),
        ),
      );

      expect(result, isA<AudioFileRegistrationFailure>());
      expect(await database.tracksDao.countAll(), 0);
      expect(await database.audioFilesDao.getById('audio-1'), isNull);
      expect(
        await database.audioFileLocationsDao.getCurrentLocation('audio-1'),
        isNull,
      );
      expect(
        await database.sourceAudioFilesDao.getForSource('source-1'),
        isEmpty,
      );
      expect(
        await database.audioFileMetadataDao.getByAudioFileId('audio-1'),
        isNull,
      );
    },
  );

  test(
    'leaves existing metadata unchanged when no snapshot is supplied',
    () async {
      await repository.registerFile(
        request(
          metadataSnapshot: const AudioFileMetadataSnapshot(
            title: 'Keep this title',
            artist: 'Artist',
            album: null,
            trackNumber: null,
            trackTotal: null,
            year: null,
            extraMetadataJson: null,
            readAt: 2500,
          ),
        ),
      );

      await repository.registerFile(
        request(
          expectedCurrentLocationId: 'location-1',
          newLocationId: null,
          observedAt: 3500,
          updatedAt: 3600,
        ),
      );

      final metadata = await database.audioFileMetadataDao.getByAudioFileId(
        'audio-1',
      );
      expect(metadata?.title, 'Keep this title');
      expect(metadata?.readAt, 2500);
    },
  );

  test(
    'returns observationTooEarly without changing the association',
    () async {
      await repository.registerFile(request());

      final result = await repository.registerFile(
        request(
          expectedCurrentLocationId: 'location-1',
          newLocationId: null,
          observedAt: 2400,
          updatedAt: 3600,
        ),
      );

      expect(result, isA<AudioFileRegistrationRejected>());
      expect(
        (result as AudioFileRegistrationRejected).reason,
        AudioFileRegistrationRejectionReason.observationTooEarly,
      );
      final association = (await database.sourceAudioFilesDao.getForSource(
        'source-1',
      )).single;
      expect(association.lastSeenAt, 2500);
      expect(association.lastScanId, 'scan-1');
    },
  );

  test('rejects registration after the ScanRun is no longer running', () async {
    await database.sourceScanDao.finishScan(
      scanId: 'scan-1',
      status: 'cancelled',
      finishedAt: 2300,
    );

    final result = await repository.registerFile(request());

    expect(result, isA<AudioFileRegistrationRejected>());
    expect(
      (result as AudioFileRegistrationRejected).reason,
      AudioFileRegistrationRejectionReason.scanNotRunning,
    );
    expect(await database.audioFilesDao.getById('audio-1'), isNull);
  });

  test('rejects registration from an unavailable Source', () async {
    await database.musicSourcesDao.updateAccessStatus(
      sourceId: 'source-1',
      accessStatus: 'permission_denied',
    );

    final result = await repository.registerFile(request());

    expect(result, isA<AudioFileRegistrationRejected>());
    expect(
      (result as AudioFileRegistrationRejected).reason,
      AudioFileRegistrationRejectionReason.sourceUnavailable,
    );
    expect(await database.audioFilesDao.getById('audio-1'), isNull);
  });

  test('rejects a reused Location ID for a different new Location', () async {
    await repository.registerFile(request());

    final result = await repository.registerFile(
      request(
        audioFileId: 'audio-2',
        locationUri: 'file:///music/other.flac',
        normalizedUri: 'file:///music/other.flac',
        newLocationId: 'location-1',
      ),
    );

    expect(result, isA<AudioFileRegistrationConflict>());
    expect(
      (result as AudioFileRegistrationConflict).reason,
      AudioFileRegistrationConflictReason.locationIdCollision,
    );
    expect(await database.audioFilesDao.getById('audio-2'), isNull);
  });

  test('rejects invalid technical snapshot before writing', () async {
    final result = await repository.registerFile(
      request(
        technicalSnapshot: const AudioFileTechnicalSnapshot(
          fileSize: -1,
          modifiedAt: null,
          format: null,
          codec: null,
          durationMs: null,
          bitrate: null,
          sampleRate: null,
          channels: null,
          bitDepth: null,
        ),
      ),
    );

    expect(result, isA<AudioFileRegistrationRejected>());
    expect(
      (result as AudioFileRegistrationRejected).reason,
      AudioFileRegistrationRejectionReason.invalidTechnicalSnapshot,
    );
    expect(await database.audioFilesDao.getById('audio-1'), isNull);
  });

  test('rejects a Source that does not exist', () async {
    final result = await repository.registerFile(
      request(sourceId: 'missing-source'),
    );

    expect(result, isA<AudioFileRegistrationRejected>());
    expect(
      (result as AudioFileRegistrationRejected).reason,
      AudioFileRegistrationRejectionReason.sourceNotFound,
    );
    expect(await database.audioFilesDao.getById('audio-1'), isNull);
  });

  test('rejects a soft-deleted Source', () async {
    await database.customStatement(
      "UPDATE music_sources SET deleted_at = 2200 WHERE source_id = 'source-1'",
    );

    final result = await repository.registerFile(request());

    expect(result, isA<AudioFileRegistrationRejected>());
    expect(
      (result as AudioFileRegistrationRejected).reason,
      AudioFileRegistrationRejectionReason.sourceDeleted,
    );
    expect(await database.audioFilesDao.getById('audio-1'), isNull);
  });

  test('rejects a ScanRun that does not exist', () async {
    final result = await repository.registerFile(
      request(scanId: 'missing-scan'),
    );

    expect(result, isA<AudioFileRegistrationRejected>());
    expect(
      (result as AudioFileRegistrationRejected).reason,
      AudioFileRegistrationRejectionReason.scanNotFound,
    );
    expect(await database.audioFilesDao.getById('audio-1'), isNull);
  });

  test('rejects a ScanRun owned by another Source', () async {
    await database.musicSourcesDao.addSource(
      sourceId: 'source-2',
      sourceUri: 'file:///backup',
      normalizedSourceUri: 'file:///backup',
      displayName: 'Backup',
      sourceType: 'folder',
      accessStatus: 'available',
      addedAt: 1000,
    );
    await createRunningScan(
      scanId: 'scan-2',
      sourceId: 'source-2',
      scanType: 'incremental',
    );

    final result = await repository.registerFile(request(scanId: 'scan-2'));

    expect(result, isA<AudioFileRegistrationRejected>());
    expect(
      (result as AudioFileRegistrationRejected).reason,
      AudioFileRegistrationRejectionReason.scanSourceMismatch,
    );
    expect(await database.audioFilesDao.getById('audio-1'), isNull);
  });

  test('rejects invalid metadata snapshot before writing', () async {
    final result = await repository.registerFile(
      request(
        metadataSnapshot: const AudioFileMetadataSnapshot(
          title: 'Track',
          artist: null,
          album: null,
          trackNumber: 0,
          trackTotal: null,
          year: null,
          extraMetadataJson: null,
          readAt: 2500,
        ),
      ),
    );

    expect(result, isA<AudioFileRegistrationRejected>());
    expect(
      (result as AudioFileRegistrationRejected).reason,
      AudioFileRegistrationRejectionReason.invalidMetadataSnapshot,
    );
    expect(await database.audioFilesDao.getById('audio-1'), isNull);
  });

  test(
    'preserves updatedAt when a later request carries an older value',
    () async {
      await repository.registerFile(request());

      final result = await repository.registerFile(
        request(
          expectedCurrentLocationId: 'location-1',
          newLocationId: null,
          observedAt: 3500,
          updatedAt: 2000,
        ),
      );

      expect(result, isA<AudioFileRegistrationSuccess>());
      final audioFile = await database.audioFilesDao.getById('audio-1');
      expect(audioFile?.updatedAt, 2600);
    },
  );

  test(
    'preserves firstSeenAt and updates relativePath on re-observation',
    () async {
      await repository.registerFile(request());

      final result = await repository.registerFile(
        request(
          expectedCurrentLocationId: 'location-1',
          newLocationId: null,
          relativePath: 'renamed/track.flac',
          observedAt: 3500,
          updatedAt: 3600,
        ),
      );

      expect(result, isA<AudioFileRegistrationSuccess>());
      final association = (await database.sourceAudioFilesDao.getForSource(
        'source-1',
      )).single;
      expect(association.firstSeenAt, 2500);
      expect(association.lastSeenAt, 3500);
      expect(association.relativePath, 'renamed/track.flac');
    },
  );

  test(
    'null expected Location conflicts when a current Location now exists',
    () async {
      await repository.registerFile(request());

      final result = await repository.registerFile(
        request(
          expectedCurrentLocationId: null,
          newLocationId: 'location-2',
          observedAt: 3500,
          updatedAt: 3600,
        ),
      );

      expect(result, isA<AudioFileRegistrationConflict>());
      final conflict = result as AudioFileRegistrationConflict;
      expect(
        conflict.reason,
        AudioFileRegistrationConflictReason.currentLocationChanged,
      );
      expect(conflict.expectedCurrentLocationId, isNull);
      expect(conflict.actualCurrentLocationId, 'location-1');
      final history = await database.audioFileLocationsDao.getLocationHistory(
        'audio-1',
      );
      expect(history, hasLength(1));
    },
  );
}
