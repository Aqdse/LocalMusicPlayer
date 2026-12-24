import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/audio_file_location_repository.dart';
import 'package:local_music_player/core/database/contracts/audio_file_metadata_repository.dart';
import 'package:local_music_player/core/database/contracts/audio_file_registration_repository.dart';
import 'package:local_music_player/core/database/contracts/audio_file_repository.dart';
import 'package:local_music_player/core/database/contracts/music_source_repository.dart';
import 'package:local_music_player/core/database/contracts/scan_repository.dart';
import 'package:local_music_player/core/database/contracts/source_audio_files_repository.dart';
import 'package:local_music_player/core/storage/storage_change_event.dart';
import 'package:local_music_player/core/database/models/audio_file_location_record.dart';
import 'package:local_music_player/core/database/models/audio_file_registration_request.dart';
import 'package:local_music_player/core/database/models/audio_file_registration_result.dart';
import 'package:local_music_player/core/database/models/music_source_record.dart';
import 'package:local_music_player/core/database/models/scan_run_record.dart';
import 'package:local_music_player/core/database/models/source_scan_state_record.dart';
import 'package:local_music_player/core/database/models/source_audio_file_scan_state_record.dart';
import 'package:local_music_player/core/storage/storage_access.dart';
import 'package:local_music_player/core/storage/storage_access_result.dart';
import 'package:local_music_player/core/storage/storage_enumeration_event.dart';
import 'package:local_music_player/core/storage/storage_file_entry.dart';
import 'package:local_music_player/core/storage/storage_reader.dart';
import 'package:local_music_player/core/storage/storage_resource_ref.dart';
import 'package:local_music_player/core/storage/storage_service.dart';
import 'package:local_music_player/features/media_library/core/audio_file_processor.dart';
import 'package:local_music_player/features/media_library/domain/audio_file_processing_result.dart';
import 'package:local_music_player/features/media_library/domain/audio_file_properties.dart';
import 'package:local_music_player/features/media_library/domain/audio_track_metadata.dart';
import 'package:local_music_player/features/media_library/data/default_track_identity_resolver.dart';
import 'package:local_music_player/features/media_library/scanner/default_media_library_scanner.dart';
import 'package:local_music_player/features/media_library/scanner/scan_progress.dart';
import 'package:local_music_player/features/media_library/scanner/scan_request.dart';
import 'package:local_music_player/features/media_library/scanner/scan_result.dart';
import 'package:local_music_player/features/media_library/scanner/scan_source_access_validator.dart';

void main() {
  group('DefaultMediaLibraryScanner', () {
    test('lists persisted paused runs for a Source, newest first', () async {
      final harness = _ScannerHarness(
        coverage: StorageEnumerationCoverage.complete,
      );
      harness.scanRepository.runs.addAll([
        const ScanRunRecord(
          scanId: 'paused-old',
          sourceId: 'source-1',
          scanType: ScanType.full,
          status: ScanRunStatus.paused,
          startedAt: 100,
          updatedAt: 200,
          finishedAt: null,
          filesDiscovered: 10,
          filesNew: 2,
          filesChanged: 1,
          errorCount: 0,
        ),
        const ScanRunRecord(
          scanId: 'completed',
          sourceId: 'source-1',
          scanType: ScanType.incremental,
          status: ScanRunStatus.completed,
          startedAt: 150,
          updatedAt: 250,
          finishedAt: 250,
          filesDiscovered: 12,
          filesNew: 2,
          filesChanged: 1,
          errorCount: 0,
        ),
        const ScanRunRecord(
          scanId: 'paused-new',
          sourceId: 'source-1',
          scanType: ScanType.light,
          status: ScanRunStatus.paused,
          startedAt: 300,
          updatedAt: 400,
          finishedAt: null,
          filesDiscovered: 4,
          filesNew: 1,
          filesChanged: 0,
          errorCount: 1,
        ),
      ]);

      final runs = await harness.scanner.getPausedRunsForSource('source-1');

      expect(runs, hasLength(2));
      expect(runs.map((run) => run.scanId), ['paused-new', 'paused-old']);
      expect(runs.first.mode, ScanMode.light);
      expect(runs.first.status, ScanStatus.paused);
      expect(runs.first.filesDiscovered, 4);
      expect(runs.first.errorCount, 1);
    });

    test('automatic request selects Full when no baseline exists', () async {
      final harness = _ScannerHarness(
        coverage: StorageEnumerationCoverage.complete,
      );
      final session = harness.scanner.start(
        const ScanRequest.automatic(sourceId: 'source-1'),
      );

      final result = await session.result.timeout(const Duration(seconds: 2));

      expect(result.outcome, ScanOutcome.completed);
      expect(result.progress.mode, ScanMode.full);
      expect(harness.scanRepository.createdScanTypes, [ScanType.full]);
      expect(harness.scanRepository.fullFinishCalls, 1);
    });

    test('automatic request retries the latest failed Full attempt', () async {
      final harness = _ScannerHarness(
        coverage: StorageEnumerationCoverage.complete,
        sourceState: const SourceScanStateRecord(
          sourceId: 'source-1',
          lastLightCheckAt: null,
          lastSuccessfulScanAt: 900,
          lastFullScanAt: 1000,
          lastScanId: 'previous-full',
          resumeCheckpoint: null,
        ),
      );
      harness.scanRepository.runs.add(const ScanRunRecord(
        scanId: 'failed-full',
        sourceId: 'source-1',
        scanType: ScanType.full,
        status: ScanRunStatus.failed,
        startedAt: 1000,
        updatedAt: 1001,
        finishedAt: 1001,
        filesDiscovered: 5,
        filesNew: 0,
        filesChanged: 0,
        errorCount: 1,
      ));

      final session = harness.scanner.start(
        const ScanRequest.automatic(sourceId: 'source-1'),
      );
      final result = await session.result.timeout(const Duration(seconds: 2));

      expect(result.outcome, ScanOutcome.completed);
      expect(result.progress.mode, ScanMode.full);
      expect(harness.scanRepository.createdScanTypes, [ScanType.full]);
      expect(harness.scanRepository.fullFinishCalls, 1);
    });

    test('successful Full establishes watcher baseline and changes force Full again', () async {
      final harness = _ScannerHarness(
        coverage: StorageEnumerationCoverage.complete,
        sourceState: const SourceScanStateRecord(
          sourceId: 'source-1',
          lastLightCheckAt: null,
          lastSuccessfulScanAt: 1000,
          lastFullScanAt: 1000,
          lastScanId: 'previous-full',
          resumeCheckpoint: null,
        ),
      );

      final first = harness.scanner.start(
        const ScanRequest.automatic(sourceId: 'source-1'),
      );
      final firstResult = await first.result.timeout(const Duration(seconds: 2));
      expect(firstResult.progress.mode, ScanMode.full);

      final second = harness.scanner.start(
        const ScanRequest.automatic(sourceId: 'source-1'),
      );
      final secondResult = await second.result.timeout(const Duration(seconds: 2));
      expect(secondResult.progress.mode, ScanMode.incremental);

      harness.changeMonitor.emit(const StorageChangeEvent(
        kind: StorageChangeKind.modified,
        path: r'C:\Music\test.mp3',
      ));
      await Future<void>.delayed(Duration.zero);

      final third = harness.scanner.start(
        const ScanRequest.automatic(sourceId: 'source-1'),
      );
      final thirdResult = await third.result.timeout(const Duration(seconds: 2));
      expect(thirdResult.progress.mode, ScanMode.full);

    });

    test('automatic request forces Full until watcher history is established', () async {
      final harness = _ScannerHarness(
        coverage: StorageEnumerationCoverage.complete,
        sourceState: const SourceScanStateRecord(
          sourceId: 'source-1',
          lastLightCheckAt: null,
          lastSuccessfulScanAt: 1000,
          lastFullScanAt: 1000,
          lastScanId: 'previous-full',
          resumeCheckpoint: null,
        ),
      );
      final session = harness.scanner.start(
        const ScanRequest.automatic(sourceId: 'source-1'),
      );

      final result = await session.result.timeout(const Duration(seconds: 2));

      expect(result.outcome, ScanOutcome.completed);
      expect(result.progress.mode, ScanMode.full);
      expect(harness.scanRepository.createdScanTypes, [ScanType.full]);
      expect(harness.scanRepository.fullFinishCalls, 1);
    });

    test(
      'registers discovered audio and finalizes a complete Full Scan',
      () async {
        final harness = _ScannerHarness(
          coverage: StorageEnumerationCoverage.complete,
        );
        final session = harness.scanner.start(
          const ScanRequest(sourceId: 'source-1', mode: ScanMode.full),
        );

        final result = await session.result.timeout(const Duration(seconds: 2));

        expect(result.outcome, ScanOutcome.completed);
        expect(result.progress.filesDiscovered, 1);
        expect(result.progress.filesNew, 1);
        expect(result.progress.errorCount, 0);
        expect(harness.registration.requests, hasLength(1));
        expect(harness.sourceAudioFiles.observations, hasLength(1));
        expect(
          harness.registration.requests.single.processingCompleted,
          isTrue,
        );
        expect(
          harness.registration.requests.single.metadataSnapshot?.title,
          'Test song',
        );
        expect(harness.registration.requests.single.trackId, 'generated-track-1');
        expect(harness.registration.requests.single.createTrack, isTrue);
        expect(harness.scanRepository.fullFinishCalls, 1);
        expect(harness.scanRepository.finishStatuses, isEmpty);
      },
    );

    test(
      'metadata errors after discovery do not block complete Full Scan coverage',
      () async {
        final harness = _ScannerHarness(
          coverage: StorageEnumerationCoverage.complete,
          metadataError: true,
        );
        final session = harness.scanner.start(
          const ScanRequest(sourceId: 'source-1', mode: ScanMode.full),
        );

        final result = await session.result.timeout(const Duration(seconds: 2));

        expect(result.outcome, ScanOutcome.completed);
        expect(result.progress.errorCount, 1);
        expect(harness.registration.requests, hasLength(1));
        expect(harness.sourceAudioFiles.observations, hasLength(1));
        expect(
          harness.registration.requests.single.processingCompleted,
          isFalse,
        );
        expect(harness.registration.requests.single.trackId, isNull);
        expect(harness.registration.requests.single.createTrack, isFalse);
        expect(harness.scanRepository.fullFinishCalls, 1);
      },
    );

    test(
      'records physical discovery before skipping a successful checkpoint',
      () async {
        final harness = _ScannerHarness(
          coverage: StorageEnumerationCoverage.complete,
          checkpoint: const SourceAudioFileScanStateRecord(
            sourceId: 'source-1',
            audioFileId: 'audio-1',
            locationId: 'location-1',
            lastScanId: 'generated-1',
            fileSize: 1234,
            modifiedAt: 500,
          ),
        );
        final session = harness.scanner.start(
          const ScanRequest(sourceId: 'source-1', mode: ScanMode.full),
        );

        final result = await session.result.timeout(const Duration(seconds: 2));

        expect(result.outcome, ScanOutcome.completed);
        expect(harness.sourceAudioFiles.observations, hasLength(1));
        expect(harness.registration.requests, isEmpty);
        expect(harness.sourceAudioFiles.observations.single.scanId, 'generated-1');
      },
    );

    test('Light skips known files even when their signature changed', () async {
      final harness = _ScannerHarness(
        coverage: StorageEnumerationCoverage.complete,
        checkpoint: const SourceAudioFileScanStateRecord(
          sourceId: 'source-1',
          audioFileId: 'audio-1',
          locationId: 'location-1',
          lastScanId: 'older-scan',
          fileSize: 1234,
          modifiedAt: 500,
        ),
        entry: const StorageFileEntry(
          resource: StorageFileRef(
            locator: r'C:\Music\test.mp3',
            normalizedLocator: r'c:\music\test.mp3',
          ),
          displayName: 'test.mp3',
          relativePath: 'test.mp3',
          sizeBytes: 9999,
          modifiedAt: 900,
        ),
      );
      final session = harness.scanner.start(
        const ScanRequest(sourceId: 'source-1', mode: ScanMode.light),
      );

      final result = await session.result.timeout(const Duration(seconds: 2));

      expect(result.outcome, ScanOutcome.completed);
      expect(harness.sourceAudioFiles.observations, hasLength(1));
      expect(harness.processor.processCalls, 0);
      expect(harness.registration.requests, isEmpty);
      expect(result.progress.filesDiscovered, 1);
    });

    test('Incremental skips known files with matching complete signatures', () async {
      final harness = _ScannerHarness(
        coverage: StorageEnumerationCoverage.complete,
        checkpoint: const SourceAudioFileScanStateRecord(
          sourceId: 'source-1',
          audioFileId: 'audio-1',
          locationId: 'location-1',
          lastScanId: 'older-scan',
          fileSize: 1234,
          modifiedAt: 500,
        ),
      );
      final session = harness.scanner.start(
        const ScanRequest(sourceId: 'source-1', mode: ScanMode.incremental),
      );

      final result = await session.result.timeout(const Duration(seconds: 2));

      expect(result.outcome, ScanOutcome.completed);
      expect(harness.processor.processCalls, 0);
      expect(harness.registration.requests, isEmpty);
    });

    test('Incremental reprocesses known files when their signature changes', () async {
      final harness = _ScannerHarness(
        coverage: StorageEnumerationCoverage.complete,
        checkpoint: const SourceAudioFileScanStateRecord(
          sourceId: 'source-1',
          audioFileId: 'audio-1',
          locationId: 'location-1',
          lastScanId: 'older-scan',
          fileSize: 1234,
          modifiedAt: 500,
        ),
        entry: const StorageFileEntry(
          resource: StorageFileRef(
            locator: r'C:\Music\test.mp3',
            normalizedLocator: r'c:\music\test.mp3',
          ),
          displayName: 'test.mp3',
          relativePath: 'test.mp3',
          sizeBytes: 1235,
          modifiedAt: 500,
        ),
      );
      final session = harness.scanner.start(
        const ScanRequest(sourceId: 'source-1', mode: ScanMode.incremental),
      );

      final result = await session.result.timeout(const Duration(seconds: 2));

      expect(result.outcome, ScanOutcome.completed);
      expect(harness.processor.processCalls, 1);
      expect(harness.registration.requests, hasLength(1));
    });

    test('Incremental processes known files when signature metadata is unknown', () async {
      final harness = _ScannerHarness(
        coverage: StorageEnumerationCoverage.complete,
        checkpoint: const SourceAudioFileScanStateRecord(
          sourceId: 'source-1',
          audioFileId: 'audio-1',
          locationId: 'location-1',
          lastScanId: 'older-scan',
          fileSize: 1234,
          modifiedAt: null,
        ),
      );
      final session = harness.scanner.start(
        const ScanRequest(sourceId: 'source-1', mode: ScanMode.incremental),
      );

      final result = await session.result.timeout(const Duration(seconds: 2));

      expect(result.outcome, ScanOutcome.completed);
      expect(harness.processor.processCalls, 1);
      expect(harness.registration.requests, hasLength(1));
    });

    test('Full processes known files from an earlier ScanRun', () async {
      final harness = _ScannerHarness(
        coverage: StorageEnumerationCoverage.complete,
        checkpoint: const SourceAudioFileScanStateRecord(
          sourceId: 'source-1',
          audioFileId: 'audio-1',
          locationId: 'location-1',
          lastScanId: 'older-scan',
          fileSize: 1234,
          modifiedAt: 500,
        ),
      );
      final session = harness.scanner.start(
        const ScanRequest(sourceId: 'source-1', mode: ScanMode.full),
      );

      final result = await session.result.timeout(const Duration(seconds: 2));

      expect(result.outcome, ScanOutcome.completed);
      expect(harness.processor.processCalls, 1);
      expect(harness.registration.requests, hasLength(1));
    });

    test('Light and Incremental use atomic non-Full finalization', () async {
      for (final mode in [ScanMode.light, ScanMode.incremental]) {
        final harness = _ScannerHarness(coverage: StorageEnumerationCoverage.complete);
        final session = harness.scanner.start(ScanRequest(sourceId: 'source-1', mode: mode));
        final result = await session.result.timeout(const Duration(seconds: 2));
        expect(result.outcome, ScanOutcome.completed);
        expect(harness.scanRepository.nonFullFinishCalls, 1);
        expect(harness.scanRepository.finishStatuses, isEmpty);
        expect(harness.scanRepository.fullFinishCalls, 0);
      }
    });

    test(
      'does not reconcile when a discovered-file observation is rejected',
      () async {
        final harness = _ScannerHarness(
          coverage: StorageEnumerationCoverage.complete,
          observationAccepted: false,
        );
        final session = harness.scanner.start(
          const ScanRequest(sourceId: 'source-1', mode: ScanMode.full),
        );

        final result = await session.result.timeout(const Duration(seconds: 2));

        expect(result.outcome, ScanOutcome.failed);
        expect(harness.sourceAudioFiles.observations, hasLength(1));
        expect(harness.registration.requests, isEmpty);
        expect(harness.scanRepository.fullFinishCalls, 0);
        expect(harness.scanRepository.finishStatuses, [ScanRunStatus.failed]);
      },
    );

    test('never reconciles unseen files after partial enumeration', () async {
      final harness = _ScannerHarness(
        coverage: StorageEnumerationCoverage.partial,
      );
      final session = harness.scanner.start(
        const ScanRequest(sourceId: 'source-1', mode: ScanMode.full),
      );

      final result = await session.result.timeout(const Duration(seconds: 2));

      expect(result.outcome, ScanOutcome.failed);
      expect(harness.scanRepository.fullFinishCalls, 0);
      expect(harness.scanRepository.finishStatuses, [ScanRunStatus.failed]);
      expect(result.progress.errorCount, greaterThan(0));
    });
  });
}

final class _ScannerHarness {
  _ScannerHarness({
    required StorageEnumerationCoverage coverage,
    SourceScanStateRecord? sourceState,
    bool metadataError = false,
    bool observationAccepted = true,
    SourceAudioFileScanStateRecord? checkpoint,
    StorageFileEntry? entry,
  }) {
    final validator = ScanSourceAccessValidator(
      musicSourceRepository: _FakeMusicSourceRepository(),
      storageAccess: _FakeStorageAccess(),
    );
    final discoveredEntry = entry ?? const StorageFileEntry(
      resource: StorageFileRef(
        locator: r'C:\Music\test.mp3',
        normalizedLocator: r'c:\music\test.mp3',
      ),
      displayName: 'test.mp3',
      relativePath: 'test.mp3',
      sizeBytes: 1234,
      modifiedAt: 500,
    );
    final storage = _FakeStorageService(
      _FakeStorageReader([
        StorageFileDiscovered(discoveredEntry),
        if (metadataError)
          StorageFileMetadataError(
            file: discoveredEntry.resource,
            message: 'Test metadata error',
          ),
        StorageEnumerationFinished(coverage),
      ]),
    );
    changeMonitor = storage.changeMonitor;
    registration = _FakeRegistrationRepository();
    processor = _FakeProcessor();
    scanRepository = _FakeScanRepository(sourceState: sourceState);
    sourceAudioFiles = _FakeSourceAudioFilesRepository(
      checkpoint: checkpoint,
      accepted: observationAccepted,
    );
    scanner = DefaultMediaLibraryScanner(
      storageService: storage,
      audioFileProcessor: processor,
      scanRepository: scanRepository,
      sourceAudioFilesRepository: sourceAudioFiles,
      audioFileLocationRepository: _FakeLocationRepository(),
      audioFileRepository: _FakeAudioFileRepository(),
      audioFileMetadataRepository: _FakeMetadataRepository(),
      audioFileRegistrationRepository: registration,
      trackIdentityResolver: DefaultTrackIdentityResolver(
        createId: () => 'generated-track-${++_trackId}',
      ),
      sourceAccessValidator: validator,
      createId: () => 'generated-${++_id}',
      nowUtcMilliseconds: () => 1000 + _id,
    );
    addTearDown(() async {
      await scanner.dispose();
      await changeMonitor.controller.close();
    });
  }

  late final DefaultMediaLibraryScanner scanner;
  late final _FakeScanRepository scanRepository;
  late final _FakeChangeMonitor changeMonitor;
  late final _FakeRegistrationRepository registration;
  late final _FakeProcessor processor;
  late final _FakeSourceAudioFilesRepository sourceAudioFiles;
  int _id = 0;
  int _trackId = 0;
}

final class _FakeMusicSourceRepository implements MusicSourceRepository {
  @override
  Future<MusicSourceRecord?> getById(String sourceId) async =>
      const MusicSourceRecord(
        sourceId: 'source-1',
        sourceUri: r'C:\Music',
        normalizedSourceUri: r'c:\music',
        displayName: 'Music',
        sourceType: MusicSourceType.folder,
        accessStatus: MusicSourceAccessStatus.available,
        isEnabled: true,
        platformAccessDataJson: null,
        addedAt: 1,
        deletedAt: null,
      );

  @override
  Future<bool> updateAccessStatus({
    required String sourceId,
    required MusicSourceAccessStatus accessStatus,
  }) async => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeStorageAccess implements StorageAccess {
  @override
  Future<StorageAccessResult> checkAccess(StorageResourceRef resource) async =>
      const StorageAccessResult(status: StorageAccessStatus.available);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeStorageService implements StorageService, StorageChangeMonitorProvider {
  _FakeStorageService(this.reader);

  @override
  final StorageReader reader;

  @override
  final _FakeChangeMonitor changeMonitor = _FakeChangeMonitor();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeChangeMonitor implements StorageChangeMonitor {
  final StreamController<StorageChangeEvent> controller =
      StreamController<StorageChangeEvent>.broadcast();

  void emit(StorageChangeEvent event) => controller.add(event);

  @override
  Stream<StorageChangeEvent> watch(String locator) => controller.stream;
}

final class _FakeStorageReader implements StorageReader {
  _FakeStorageReader(this.events);

  final List<StorageEnumerationEvent> events;

  @override
  Stream<StorageEnumerationEvent> enumerate(StorageResourceRef resource) =>
      Stream<StorageEnumerationEvent>.fromIterable(events);
}

final class _FakeProcessor implements AudioFileProcessor {
  int processCalls = 0;

  @override
  Future<AudioFileProcessingResult> process(StorageFileEntry entry) async {
    processCalls++;
    return const AudioFileProcessingResult.completed(
      technicalProperties: AudioFileProperties(
        duration: Duration(minutes: 3),
        bitrate: 320000,
        sampleRate: 44100,
      ),
      metadata: AudioTrackMetadata(title: 'Test song', artist: 'Test artist'),
    );
  }
}

final class _FakeScanRepository implements ScanRepository {
  _FakeScanRepository({this.sourceState});

  final SourceScanStateRecord? sourceState;
  final List<ScanType> createdScanTypes = [];
  int fullFinishCalls = 0;
  int nonFullFinishCalls = 0;
  final List<ScanRunStatus> finishStatuses = [];
  final List<ScanRunRecord> runs = [];
  final Map<String, Set<String>> discoveredLocations = {};

  @override
  Future<List<ScanRunRecord>> getRunsForSource(String sourceId) async =>
      runs.where((run) => run.sourceId == sourceId).toList(growable: false);

  @override
  Future<int> countDistinctTracksForScan(String scanId) async => 0;

  @override
  Future<void> createScanRun({
    required String scanId,
    required String sourceId,
    required ScanType scanType,
    required int createdAt,
  }) async {
    createdScanTypes.add(scanType);
  }

  @override
  Future<SourceScanStateRecord?> getStateForSource(String sourceId) async =>
      sourceState;

  @override
  Future<bool> markStarted({
    required String scanId,
    required int startedAt,
  }) async => true;

  @override
  Future<int?> recordDiscoveredLocation({
    required String scanId,
    required String normalizedUri,
    required int discoveredAt,
  }) async {
    final locations = discoveredLocations.putIfAbsent(
      scanId,
      () => <String>{},
    );
    locations.add(normalizedUri);
    return locations.length;
  }

  @override
  Future<bool> updateProgress({
    required String scanId,
    required int filesDiscovered,
    required int filesNew,
    required int filesChanged,
    required int errorCount,
    required int updatedAt,
  }) async => true;

  @override
  Future<bool> finishNonFullScan({required String scanId, required int finishedAt}) async {
    nonFullFinishCalls++;
    return true;
  }

  @override
  Future<bool> finishSuccessfulFullScan({
    required String scanId,
    required bool coverageComplete,
    required int finishedAt,
  }) async {
    if (!coverageComplete) return false;
    fullFinishCalls++;
    return true;
  }

  @override
  Future<bool> finishScan({
    required String scanId,
    required ScanRunStatus status,
    required int finishedAt,
  }) async {
    finishStatuses.add(status);
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeSourceAudioFilesRepository
    implements SourceAudioFilesRepository {
  _FakeSourceAudioFilesRepository({
    this.checkpoint,
    this.accepted = true,
  });

  final SourceAudioFileScanStateRecord? checkpoint;
  final bool accepted;
  final List<({String scanId, String sourceId, String normalizedUri, int observedAt})>
      observations = [];

  @override
  Future<bool> markDiscovered({
    required String scanId,
    required String sourceId,
    required String normalizedUri,
    required int observedAt,
  }) async {
    observations.add((
      scanId: scanId,
      sourceId: sourceId,
      normalizedUri: normalizedUri,
      observedAt: observedAt,
    ));
    return accepted;
  }

  @override
  Future<SourceAudioFileScanStateRecord?> getScanStateForLocation({
    required String sourceId,
    required String normalizedUri,
  }) async => checkpoint;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeLocationRepository implements AudioFileLocationRepository {
  @override
  Future<AudioFileLocationRecord?> getCurrentLocationByNormalizedUri(
    String normalizedUri,
  ) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeAudioFileRepository implements AudioFileRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeMetadataRepository implements AudioFileMetadataRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeRegistrationRepository
    implements AudioFileRegistrationRepository {
  final List<AudioFileRegistrationRequest> requests = [];

  @override
  Future<AudioFileRegistrationResult> registerFile(
    AudioFileRegistrationRequest request,
  ) async {
    requests.add(request);
    return AudioFileRegistrationSuccess(
      audioFileId: request.audioFileId,
      locationId: request.newLocationId!,
      audioFileCreated: true,
      locationAction: AudioFileRegistrationLocationAction.created,
      associationCreated: true,
      metadataAction: AudioFileRegistrationMetadataAction.inserted,
      checkpoint: AudioFileRegistrationCheckpoint.recorded,
    );
  }
}
