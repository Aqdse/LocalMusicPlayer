import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/audio_file_location_repository.dart';
import 'package:local_music_player/core/database/contracts/audio_file_metadata_repository.dart';
import 'package:local_music_player/core/database/contracts/audio_file_registration_repository.dart';
import 'package:local_music_player/core/database/contracts/audio_file_repository.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/models/audio_file_registration_request.dart';
import 'package:local_music_player/core/database/models/audio_file_registration_result.dart';
import 'package:local_music_player/core/database/models/music_source_record.dart';
import 'package:local_music_player/core/database/models/scan_run_record.dart';
import 'package:local_music_player/core/database/repositories/drift_music_source_repository.dart';
import 'package:local_music_player/core/database/repositories/drift_audio_file_location_repository.dart';
import 'package:local_music_player/core/database/repositories/drift_audio_file_metadata_repository.dart';
import 'package:local_music_player/core/database/repositories/drift_audio_file_repository.dart';
import 'package:local_music_player/core/database/repositories/drift_audio_file_registration_repository.dart';
import 'package:local_music_player/core/database/repositories/drift_source_audio_files_repository.dart';
import 'package:local_music_player/core/database/repositories/drift_scan_repository.dart';
import 'package:local_music_player/core/storage/storage_access.dart';
import 'package:local_music_player/core/storage/storage_access_result.dart';
import 'package:local_music_player/core/storage/storage_enumeration_event.dart';
import 'package:local_music_player/core/storage/storage_file_entry.dart';
import 'package:local_music_player/core/storage/storage_reader.dart';
import 'package:local_music_player/core/storage/storage_resource_ref.dart';
import 'package:local_music_player/core/storage/storage_service.dart';
import 'package:local_music_player/features/media_library/core/audio_file_processor.dart';
import 'package:local_music_player/features/media_library/domain/audio_file_processing_result.dart';
import 'package:local_music_player/features/media_library/data/default_track_identity_resolver.dart';
import 'package:local_music_player/features/media_library/scanner/default_media_library_scanner.dart';
import 'package:local_music_player/features/media_library/scanner/scan_request.dart';
import 'package:local_music_player/features/media_library/scanner/scan_result.dart';
import 'package:local_music_player/features/media_library/scanner/scan_source_access_validator.dart';

void main() {
  group('DefaultMediaLibraryScanner with Drift repositories', () {
    late AppDatabase database;
    late DriftScanRepository scanRepository;
    late _LifecycleStorageReader storageReader;
    late DefaultMediaLibraryScanner scanner;
    var clock = 1000;

    setUp(() async {
      database = AppDatabase(NativeDatabase.memory());
      await database.customSelect('SELECT 1').get();

      final sourceRepository = DriftMusicSourceRepository(
        database.musicSourcesDao,
      );
      scanRepository = DriftScanRepository(database.sourceScanDao);
      await sourceRepository.addSource(
        sourceId: 'source-1',
        sourceUri: 'file:///music',
        normalizedSourceUri: 'file:///music',
        displayName: 'Music',
        sourceType: MusicSourceType.folder,
        accessStatus: MusicSourceAccessStatus.available,
        addedAt: 1,
      );

      storageReader = _LifecycleStorageReader();
      scanner = DefaultMediaLibraryScanner(
        storageService: _TestStorageService(storageReader),
        audioFileProcessor: const _UnusedProcessor(),
        scanRepository: scanRepository,
        sourceAudioFilesRepository: DriftSourceAudioFilesRepository(
          database.sourceAudioFilesDao,
        ),
        audioFileLocationRepository: _UnusedLocationRepository(),
        audioFileRepository: _UnusedAudioFileRepository(),
        audioFileMetadataRepository: _UnusedMetadataRepository(),
        audioFileRegistrationRepository: _UnusedRegistrationRepository(),
        trackIdentityResolver: DefaultTrackIdentityResolver(createId: () => 'track-1'),
        sourceAccessValidator: ScanSourceAccessValidator(
          musicSourceRepository: sourceRepository,
          storageAccess: const _AvailableStorageAccess(),
        ),
        createId: () => 'scan-1',
        nowUtcMilliseconds: () => ++clock,
      );
    });

    tearDown(() async {
      await database.close();
    });

    test('persists pause and resumes the same ScanRun', () async {
      final firstSession = scanner.start(
        const ScanRequest(sourceId: 'source-1', mode: ScanMode.incremental),
      );
      await storageReader.firstErrorEmitted.future;
      await _waitForErrorCount(scanRepository, 'scan-1');

      expect(await firstSession.pause(), isTrue);
      final pausedResult = await firstSession.result.timeout(
        const Duration(seconds: 2),
      );
      expect(pausedResult.outcome, ScanOutcome.paused);

      var run = await scanRepository.getById('scan-1');
      expect(run!.status, ScanRunStatus.paused);
      expect(run.errorCount, 1);

      final resumedSession = await scanner.resume('scan-1');
      final resumedResult = await resumedSession.result.timeout(
        const Duration(seconds: 2),
      );

      expect(resumedResult.outcome, ScanOutcome.completed);
      run = await scanRepository.getById('scan-1');
      expect(run!.status, ScanRunStatus.completed);
      expect(run.errorCount, 1);
      expect(run.finishedAt, isNotNull);
      expect(await scanRepository.getStateForSource('source-1'), isNull);
      expect(storageReader.enumerationCount, 2);
    });


    test(
      'Full Scan resume keeps rediscovered checkpointed files and marks '
      'files missing from the resumed enumeration as not seen',
      () async {
        await scanRepository.createScanRun(
          scanId: 'scan-1',
          sourceId: 'source-1',
          scanType: ScanType.full,
          createdAt: 1000,
        );
        expect(
          await scanRepository.markStarted(scanId: 'scan-1', startedAt: 2000),
          isTrue,
        );

        await database.customStatement("""
          INSERT INTO audio_files (
            audio_file_id, file_size, modified_at, format, codec,
            duration_ms, bitrate, sample_rate, channels, bit_depth,
            created_at, updated_at
          ) VALUES
            ('audio-missing', 2048, 2100, 'flac', 'flac',
             180000, 900000, 44100, 2, 24, 1000, 1000),
            ('audio-checkpoint', 4096, 2500, 'flac', 'flac',
             180000, 900000, 44100, 2, 24, 1000, 1000)
        """);
        await database.customStatement("""
          INSERT INTO audio_file_locations (
            location_id, audio_file_id, location_uri, normalized_uri,
            is_current, valid_from
          ) VALUES
            ('location-missing', 'audio-missing',
             'file:///music/missing.flac', 'file:///music/missing.flac', 1, 1000),
            ('location-checkpoint', 'audio-checkpoint',
             'file:///music/checkpoint.flac', 'file:///music/checkpoint.flac', 1, 1000)
        """);
        await database.customStatement("""
          INSERT INTO source_audio_files (
            source_id, audio_file_id, location_id, first_seen_at,
            last_seen_at, last_scan_id, presence_status
          ) VALUES
            ('source-1', 'audio-missing', 'location-missing',
             1000, 1100, NULL, 'present'),
            ('source-1', 'audio-checkpoint', 'location-checkpoint',
             1000, 1200, 'scan-1', 'present')
        """);

        final sourceAudioFilesRepository = DriftSourceAudioFilesRepository(
          database.sourceAudioFilesDao,
        );
        expect(
          await sourceAudioFilesRepository.markDiscovered(
            scanId: 'scan-1',
            sourceId: 'source-1',
            normalizedUri: 'file:///music/missing.flac',
            observedAt: 3000,
          ),
          isTrue,
        );
        expect(
          await sourceAudioFilesRepository.markDiscovered(
            scanId: 'scan-1',
            sourceId: 'source-1',
            normalizedUri: 'file:///music/checkpoint.flac',
            observedAt: 3100,
          ),
          isTrue,
        );

        // Simulate interruption after both files were observed in attempt 1.
        // Pausing clears that attempt's TEMP observation set.
        expect(
          await scanRepository.pauseScan(scanId: 'scan-1', updatedAt: 3200),
          isTrue,
        );

        storageReader.nextEvents = [
          StorageFileDiscovered(
            StorageFileEntry(
              resource: const StorageFileRef(
                locator: 'file:///music/checkpoint.flac',
                normalizedLocator: 'file:///music/checkpoint.flac',
              ),
              displayName: 'checkpoint.flac',
              relativePath: 'checkpoint.flac',
              sizeBytes: 4096,
              modifiedAt: 2500,
            ),
          ),
          const StorageEnumerationFinished(
            StorageEnumerationCoverage.complete,
          ),
        ];

        final resumedSession = await scanner.resume('scan-1');
        final result = await resumedSession.result.timeout(
          const Duration(seconds: 2),
        );

        expect(result.outcome, ScanOutcome.completed);
        expect(storageReader.enumerationCount, 1);

        final associations = await database.customSelect(
          """
          SELECT audio_file_id, presence_status, last_seen_at
          FROM source_audio_files
          WHERE source_id = 'source-1'
          ORDER BY audio_file_id
          """,
        ).get();
        final byAudioFileId = {
          for (final row in associations)
            row.read<String>('audio_file_id'): row,
        };

        expect(
          byAudioFileId['audio-missing']!.read<String>('presence_status'),
          'not_seen',
        );
        expect(
          byAudioFileId['audio-checkpoint']!.read<String>('presence_status'),
          'present',
        );
        expect(
          byAudioFileId['audio-checkpoint']!.read<int>('last_seen_at'),
          3100,
        );

        final run = await scanRepository.getById('scan-1');
        expect(run!.status, ScanRunStatus.completed);
        expect(run.finishedAt, isNotNull);
      },
    );

    test(
      'Full Scan reconciles physical presence when real file processing fails',
      () async {
        await database.customStatement("""
          INSERT INTO audio_files (
            audio_file_id, file_size, modified_at, format, codec,
            duration_ms, bitrate, sample_rate, channels, bit_depth,
            created_at, updated_at
          ) VALUES
            ('audio-discovered', 2048, 900, 'flac', 'flac',
             180000, 900000, 44100, 2, 24, 800, 800),
            ('audio-absent', 4096, 900, 'flac', 'flac',
             180000, 900000, 44100, 2, 24, 800, 800)
        """);
        await database.customStatement("""
          INSERT INTO audio_file_locations (
            location_id, audio_file_id, location_uri, normalized_uri,
            is_current, valid_from
          ) VALUES
            ('location-discovered', 'audio-discovered',
             'file:///music/discovered.flac',
             'file:///music/discovered.flac', 1, 800),
            ('location-absent', 'audio-absent',
             'file:///music/absent.flac',
             'file:///music/absent.flac', 1, 800)
        """);
        await database.customStatement("""
          INSERT INTO source_audio_files (
            source_id, audio_file_id, location_id, first_seen_at,
            last_seen_at, last_scan_id, presence_status
          ) VALUES
            ('source-1', 'audio-discovered', 'location-discovered',
             800, 900, NULL, 'present'),
            ('source-1', 'audio-absent', 'location-absent',
             800, 850, NULL, 'present')
        """);

        final sourceRepository = DriftMusicSourceRepository(
          database.musicSourcesDao,
        );
        final driftScanner = DefaultMediaLibraryScanner(
          storageService: _TestStorageService(storageReader),
          audioFileProcessor: const _FailingProcessor(),
          scanRepository: scanRepository,
          sourceAudioFilesRepository: DriftSourceAudioFilesRepository(
            database.sourceAudioFilesDao,
          ),
          audioFileLocationRepository: DriftAudioFileLocationRepository(
            database.audioFileLocationsDao,
          ),
          audioFileRepository: DriftAudioFileRepository(
            database.audioFilesDao,
          ),
          audioFileMetadataRepository: DriftAudioFileMetadataRepository(
            database.audioFileMetadataDao,
          ),
          audioFileRegistrationRepository: DriftAudioFileRegistrationRepository(
            database.audioFileRegistrationDao,
          ),
          trackIdentityResolver: DefaultTrackIdentityResolver(
            createId: () => 'unused-track',
          ),
          sourceAccessValidator: ScanSourceAccessValidator(
            musicSourceRepository: sourceRepository,
            storageAccess: const _AvailableStorageAccess(),
          ),
          createId: () => 'scan-1',
          nowUtcMilliseconds: () => ++clock,
        );

        storageReader.nextEvents = [
          StorageFileDiscovered(
            StorageFileEntry(
              resource: const StorageFileRef(
                locator: 'file:///music/discovered.flac',
                normalizedLocator: 'file:///music/discovered.flac',
              ),
              displayName: 'discovered.flac',
              relativePath: 'discovered.flac',
              sizeBytes: 2048,
              modifiedAt: 900,
            ),
          ),
          const StorageEnumerationFinished(
            StorageEnumerationCoverage.complete,
          ),
        ];

        final session = driftScanner.start(
          const ScanRequest(sourceId: 'source-1', mode: ScanMode.full),
        );
        final result = await session.result.timeout(
          const Duration(seconds: 3),
        );

        expect(result.outcome, ScanOutcome.completed);
        final associations = await database.customSelect("""
          SELECT audio_file_id, presence_status, last_seen_at, last_scan_id
          FROM source_audio_files
          WHERE source_id = 'source-1'
          ORDER BY audio_file_id
        """).get();
        final byAudioFileId = {
          for (final row in associations)
            row.read<String>('audio_file_id'): row,
        };

        expect(
          byAudioFileId['audio-discovered']!
              .read<String>('presence_status'),
          'present',
        );
        expect(
          byAudioFileId['audio-discovered']!.read<int>('last_seen_at'),
          greaterThan(900),
        );
        expect(
          byAudioFileId['audio-discovered']!
              .readNullable<String>('last_scan_id'),
          isNull,
        );
        expect(
          byAudioFileId['audio-absent']!.read<String>('presence_status'),
          'not_seen',
        );

        final run = await scanRepository.getById('scan-1');
        expect(run!.status, ScanRunStatus.completed);
        expect(run.filesDiscovered, 1);
        expect(run.errorCount, 1);
        expect(run.finishedAt, isNotNull);
      },
    );

    test(
      'counts a failed file once when the same ScanRun resumes and rediscovers it',
      () async {
        final entry = StorageFileEntry(
          resource: const StorageFileRef(
            locator: 'file:///music/retry.flac',
            normalizedLocator: 'file:///music/retry.flac',
          ),
          displayName: 'retry.flac',
          relativePath: 'retry.flac',
          sizeBytes: 2048,
          modifiedAt: 900,
        );
        final processor = _GatedFailingProcessor();
        final sourceRepository = DriftMusicSourceRepository(
          database.musicSourcesDao,
        );
        final driftScanner = DefaultMediaLibraryScanner(
          storageService: _TestStorageService(storageReader),
          audioFileProcessor: processor,
          scanRepository: scanRepository,
          sourceAudioFilesRepository: DriftSourceAudioFilesRepository(
            database.sourceAudioFilesDao,
          ),
          audioFileLocationRepository: DriftAudioFileLocationRepository(
            database.audioFileLocationsDao,
          ),
          audioFileRepository: DriftAudioFileRepository(database.audioFilesDao),
          audioFileMetadataRepository: DriftAudioFileMetadataRepository(
            database.audioFileMetadataDao,
          ),
          audioFileRegistrationRepository: DriftAudioFileRegistrationRepository(
            database.audioFileRegistrationDao,
          ),
          trackIdentityResolver: DefaultTrackIdentityResolver(
            createId: () => 'retry-track',
          ),
          sourceAccessValidator: ScanSourceAccessValidator(
            musicSourceRepository: sourceRepository,
            storageAccess: const _AvailableStorageAccess(),
          ),
          createId: () => 'scan-1',
          nowUtcMilliseconds: () => ++clock,
        );

        storageReader.nextEvents = [
          StorageFileDiscovered(entry),
          const StorageEnumerationFinished(
            StorageEnumerationCoverage.complete,
          ),
        ];
        final firstSession = driftScanner.start(
          const ScanRequest(sourceId: 'source-1', mode: ScanMode.full),
        );
        await processor.started.future.timeout(const Duration(seconds: 2));
        final pauseFuture = firstSession.pause();
        processor.release.complete();
        expect(await pauseFuture, isTrue);
        expect(
          (await firstSession.result.timeout(const Duration(seconds: 2))).outcome,
          ScanOutcome.paused,
        );

        var run = await scanRepository.getById('scan-1');
        expect(run!.status, ScanRunStatus.paused);
        expect(run.filesDiscovered, 1);
        expect(run.errorCount, 1);

        storageReader.nextEvents = [
          StorageFileDiscovered(entry),
          const StorageEnumerationFinished(
            StorageEnumerationCoverage.complete,
          ),
        ];
        final resumedSession = await driftScanner.resume('scan-1');
        final resumedResult = await resumedSession.result.timeout(
          const Duration(seconds: 3),
        );

        expect(resumedResult.outcome, ScanOutcome.completed);
        run = await scanRepository.getById('scan-1');
        expect(run!.status, ScanRunStatus.completed);
        expect(run.filesDiscovered, 1);
        expect(run.errorCount, 2);
        expect(storageReader.enumerationCount, 2);
        expect(
          await database.customSelect(
            'SELECT COUNT(*) AS count FROM source_scan_discovered_locations',
          ).getSingle().then((row) => row.read<int>('count')),
          0,
          reason: 'The per-run ledger is cleaned after terminal completion.',
        );
      },
    );

    test('Full Scan with failed enumeration never reconciles unseen associations', () async {
      await database.customStatement("""
        INSERT INTO audio_files (
          audio_file_id, file_size, modified_at, format, codec,
          duration_ms, bitrate, sample_rate, channels, bit_depth,
          created_at, updated_at
        ) VALUES ('audio-existing', 2048, 900, 'flac', 'flac',
                  180000, 900000, 44100, 2, 24, 800, 800)
      """);
      await database.customStatement("""
        INSERT INTO audio_file_locations (
          location_id, audio_file_id, location_uri, normalized_uri,
          is_current, valid_from
        ) VALUES ('location-existing', 'audio-existing',
                  'file:///music/existing.flac',
                  'file:///music/existing.flac', 1, 800)
      """);
      await database.customStatement("""
        INSERT INTO source_audio_files (
          source_id, audio_file_id, location_id, first_seen_at,
          last_seen_at, last_scan_id, presence_status
        ) VALUES ('source-1', 'audio-existing', 'location-existing',
                  800, 900, NULL, 'present')
      """);
      storageReader.nextEvents = [
        const StorageEnumerationFinished(StorageEnumerationCoverage.failed),
      ];

      final session = scanner.start(
        const ScanRequest(sourceId: 'source-1', mode: ScanMode.full),
      );
      final result = await session.result.timeout(const Duration(seconds: 2));

      expect(result.outcome, ScanOutcome.failed);
      final association = await database.sourceAudioFilesDao.getForSource('source-1');
      expect(association.single.presenceStatus, 'present');
      final run = await scanRepository.getById('scan-1');
      expect(run!.status, ScanRunStatus.failed);
      expect(await scanRepository.getStateForSource('source-1'), isNull);
    });

    test('Full Scan cancellation never reconciles unseen associations', () async {
      await database.customStatement("""
        INSERT INTO audio_files (
          audio_file_id, file_size, modified_at, format, codec,
          duration_ms, bitrate, sample_rate, channels, bit_depth,
          created_at, updated_at
        ) VALUES ('audio-existing', 2048, 900, 'flac', 'flac',
                  180000, 900000, 44100, 2, 24, 800, 800)
      """);
      await database.customStatement("""
        INSERT INTO audio_file_locations (
          location_id, audio_file_id, location_uri, normalized_uri,
          is_current, valid_from
        ) VALUES ('location-existing', 'audio-existing',
                  'file:///music/existing.flac',
                  'file:///music/existing.flac', 1, 800)
      """);
      await database.customStatement("""
        INSERT INTO source_audio_files (
          source_id, audio_file_id, location_id, first_seen_at,
          last_seen_at, last_scan_id, presence_status
        ) VALUES ('source-1', 'audio-existing', 'location-existing',
                  800, 900, NULL, 'present')
      """);

      final session = scanner.start(
        const ScanRequest(sourceId: 'source-1', mode: ScanMode.full),
      );
      await storageReader.firstErrorEmitted.future;
      await _waitForErrorCount(scanRepository, 'scan-1');
      expect(await session.cancel(), isTrue);
      final result = await session.result.timeout(const Duration(seconds: 2));

      expect(result.outcome, ScanOutcome.cancelled);
      final association = await database.sourceAudioFilesDao.getForSource('source-1');
      expect(association.single.presenceStatus, 'present');
      final run = await scanRepository.getById('scan-1');
      expect(run!.status, ScanRunStatus.cancelled);
      expect(await scanRepository.getStateForSource('source-1'), isNull);
    });

    test('Full Scan with failed enumeration never reconciles unseen associations', () async {
      await database.customStatement("""
        INSERT INTO audio_files (
          audio_file_id, file_size, modified_at, format, codec,
          duration_ms, bitrate, sample_rate, channels, bit_depth,
          created_at, updated_at
        ) VALUES ('audio-existing', 2048, 900, 'flac', 'flac',
                  180000, 900000, 44100, 2, 24, 800, 800)
      """);
      await database.customStatement("""
        INSERT INTO audio_file_locations (
          location_id, audio_file_id, location_uri, normalized_uri,
          is_current, valid_from
        ) VALUES ('location-existing', 'audio-existing',
                  'file:///music/existing.flac',
                  'file:///music/existing.flac', 1, 800)
      """);
      await database.customStatement("""
        INSERT INTO source_audio_files (
          source_id, audio_file_id, location_id, first_seen_at,
          last_seen_at, last_scan_id, presence_status
        ) VALUES ('source-1', 'audio-existing', 'location-existing',
                  800, 900, NULL, 'present')
      """);
      storageReader.nextEvents = [
        const StorageEnumerationFinished(StorageEnumerationCoverage.failed),
      ];
      final session = scanner.start(
        const ScanRequest(sourceId: 'source-1', mode: ScanMode.full),
      );
      final result = await session.result.timeout(const Duration(seconds: 2));
      expect(result.outcome, ScanOutcome.failed);
      final association = await database.sourceAudioFilesDao.getForSource('source-1');
      expect(association.single.presenceStatus, 'present');
      final run = await scanRepository.getById('scan-1');
      expect(run!.status, ScanRunStatus.failed);
      expect(await scanRepository.getStateForSource('source-1'), isNull);
    });

    test('Full Scan cancellation never reconciles unseen associations', () async {
      await database.customStatement("""
        INSERT INTO audio_files (
          audio_file_id, file_size, modified_at, format, codec,
          duration_ms, bitrate, sample_rate, channels, bit_depth,
          created_at, updated_at
        ) VALUES ('audio-existing', 2048, 900, 'flac', 'flac',
                  180000, 900000, 44100, 2, 24, 800, 800)
      """);
      await database.customStatement("""
        INSERT INTO audio_file_locations (
          location_id, audio_file_id, location_uri, normalized_uri,
          is_current, valid_from
        ) VALUES ('location-existing', 'audio-existing',
                  'file:///music/existing.flac',
                  'file:///music/existing.flac', 1, 800)
      """);
      await database.customStatement("""
        INSERT INTO source_audio_files (
          source_id, audio_file_id, location_id, first_seen_at,
          last_seen_at, last_scan_id, presence_status
        ) VALUES ('source-1', 'audio-existing', 'location-existing',
                  800, 900, NULL, 'present')
      """);
      final session = scanner.start(
        const ScanRequest(sourceId: 'source-1', mode: ScanMode.full),
      );
      await storageReader.firstErrorEmitted.future;
      await _waitForErrorCount(scanRepository, 'scan-1');
      expect(await session.cancel(), isTrue);
      final result = await session.result.timeout(const Duration(seconds: 2));
      expect(result.outcome, ScanOutcome.cancelled);
      final association = await database.sourceAudioFilesDao.getForSource('source-1');
      expect(association.single.presenceStatus, 'present');
      final run = await scanRepository.getById('scan-1');
      expect(run!.status, ScanRunStatus.cancelled);
      expect(await scanRepository.getStateForSource('source-1'), isNull);
    });

    test('persists cancellation and keeps committed progress', () async {
      final session = scanner.start(
        const ScanRequest(sourceId: 'source-1', mode: ScanMode.incremental),
      );
      await storageReader.firstErrorEmitted.future;
      await _waitForErrorCount(scanRepository, 'scan-1');

      expect(await session.cancel(), isTrue);
      final result = await session.result.timeout(const Duration(seconds: 2));

      expect(result.outcome, ScanOutcome.cancelled);
      final run = await scanRepository.getById('scan-1');
      expect(run!.status, ScanRunStatus.cancelled);
      expect(run.errorCount, 1);
      expect(run.finishedAt, isNotNull);
      expect(await scanRepository.getStateForSource('source-1'), isNull);
    });
  });
}

Future<void> _waitForErrorCount(
  DriftScanRepository repository,
  String scanId,
) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    final run = await repository.getById(scanId);
    if (run?.errorCount == 1) return;
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  fail('Scanner did not persist the expected error counter.');
}

final class _LifecycleStorageReader implements StorageReader {
  final Completer<void> firstErrorEmitted = Completer<void>();
  var enumerationCount = 0;
  List<StorageEnumerationEvent>? nextEvents;

  @override
  Stream<StorageEnumerationEvent> enumerate(StorageResourceRef resource) {
    enumerationCount++;
    final events = nextEvents;
    if (events != null) {
      nextEvents = null;
      return Stream<StorageEnumerationEvent>.fromIterable(events);
    }
    if (enumerationCount == 1) {
      late final StreamController<StorageEnumerationEvent> controller;
      controller = StreamController<StorageEnumerationEvent>(
        onListen: () {
          scheduleMicrotask(() {
            controller.add(
              StorageSubtreeError(
                resource: resource,
                message: 'Simulated subtree error',
              ),
            );
            if (!firstErrorEmitted.isCompleted) {
              firstErrorEmitted.complete();
            }
          });
        },
        onCancel: () => controller.close(),
      );
      return controller.stream;
    }

    return Stream<StorageEnumerationEvent>.value(
      const StorageEnumerationFinished(StorageEnumerationCoverage.complete),
    );
  }
}

final class _TestStorageService implements StorageService {
  const _TestStorageService(this.reader);

  @override
  final StorageReader reader;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _AvailableStorageAccess implements StorageAccess {
  const _AvailableStorageAccess();

  @override
  Future<StorageAccessResult> checkAccess(StorageResourceRef resource) async =>
      const StorageAccessResult(status: StorageAccessStatus.available);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _GatedFailingProcessor implements AudioFileProcessor {
  final Completer<void> started = Completer<void>();
  final Completer<void> release = Completer<void>();

  @override
  Future<AudioFileProcessingResult> process(StorageFileEntry entry) async {
    if (!started.isCompleted) started.complete();
    await release.future;
    return const AudioFileProcessingResult.failed(
      failure: AudioFileProcessingFailure.inspectionFailed,
    );
  }
}

final class _FailingProcessor implements AudioFileProcessor {
  const _FailingProcessor();

  @override
  Future<AudioFileProcessingResult> process(StorageFileEntry entry) async =>
      const AudioFileProcessingResult.failed(
        failure: AudioFileProcessingFailure.inspectionFailed,
      );
}

final class _UnusedProcessor implements AudioFileProcessor {
  const _UnusedProcessor();

  @override
  Future<AudioFileProcessingResult> process(StorageFileEntry entry) async =>
      const AudioFileProcessingResult.unsupported();
}

final class _UnusedLocationRepository implements AudioFileLocationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _UnusedAudioFileRepository implements AudioFileRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _UnusedMetadataRepository implements AudioFileMetadataRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _UnusedRegistrationRepository
    implements AudioFileRegistrationRepository {
  @override
  Future<AudioFileRegistrationResult> registerFile(
    AudioFileRegistrationRequest request,
  ) async => throw StateError('File registration is not used in this test.');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
