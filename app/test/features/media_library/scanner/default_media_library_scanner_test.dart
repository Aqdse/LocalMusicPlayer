import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/audio_file_location_repository.dart';
import 'package:local_music_player/core/database/contracts/audio_file_metadata_repository.dart';
import 'package:local_music_player/core/database/contracts/audio_file_registration_repository.dart';
import 'package:local_music_player/core/database/contracts/audio_file_repository.dart';
import 'package:local_music_player/core/database/contracts/music_source_repository.dart';
import 'package:local_music_player/core/database/contracts/scan_repository.dart';
import 'package:local_music_player/core/database/contracts/source_audio_files_repository.dart';
import 'package:local_music_player/core/database/models/audio_file_location_record.dart';
import 'package:local_music_player/core/database/models/audio_file_registration_request.dart';
import 'package:local_music_player/core/database/models/audio_file_registration_result.dart';
import 'package:local_music_player/core/database/models/music_source_record.dart';
import 'package:local_music_player/core/database/models/scan_run_record.dart';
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
import 'package:local_music_player/features/media_library/scanner/scan_request.dart';
import 'package:local_music_player/features/media_library/scanner/scan_result.dart';
import 'package:local_music_player/features/media_library/scanner/scan_source_access_validator.dart';

void main() {
  group('DefaultMediaLibraryScanner', () {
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
        expect(
          harness.registration.requests.single.processingCompleted,
          isFalse,
        );
        expect(harness.registration.requests.single.trackId, isNull);
        expect(harness.registration.requests.single.createTrack, isFalse);
        expect(harness.scanRepository.fullFinishCalls, 1);
      },
    );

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
    bool metadataError = false,
  }) {
    final validator = ScanSourceAccessValidator(
      musicSourceRepository: _FakeMusicSourceRepository(),
      storageAccess: _FakeStorageAccess(),
    );
    final entry = StorageFileEntry(
      resource: const StorageFileRef(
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
        StorageFileDiscovered(entry),
        if (metadataError)
          StorageFileMetadataError(
            file: entry.resource,
            message: 'Test metadata error',
          ),
        StorageEnumerationFinished(coverage),
      ]),
    );
    registration = _FakeRegistrationRepository();
    scanRepository = _FakeScanRepository();
    scanner = DefaultMediaLibraryScanner(
      storageService: storage,
      audioFileProcessor: _FakeProcessor(),
      scanRepository: scanRepository,
      sourceAudioFilesRepository: _FakeSourceAudioFilesRepository(),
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
  }

  late final DefaultMediaLibraryScanner scanner;
  late final _FakeScanRepository scanRepository;
  late final _FakeRegistrationRepository registration;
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

final class _FakeStorageService implements StorageService {
  _FakeStorageService(this.reader);

  @override
  final StorageReader reader;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeStorageReader implements StorageReader {
  _FakeStorageReader(this.events);

  final List<StorageEnumerationEvent> events;

  @override
  Stream<StorageEnumerationEvent> enumerate(StorageResourceRef resource) =>
      Stream<StorageEnumerationEvent>.fromIterable(events);
}

final class _FakeProcessor implements AudioFileProcessor {
  @override
  Future<AudioFileProcessingResult> process(StorageFileEntry entry) async =>
      const AudioFileProcessingResult.completed(
        technicalProperties: AudioFileProperties(
          duration: Duration(minutes: 3),
          bitrate: 320000,
          sampleRate: 44100,
        ),
        metadata: AudioTrackMetadata(title: 'Test song', artist: 'Test artist'),
      );
}

final class _FakeScanRepository implements ScanRepository {
  int fullFinishCalls = 0;
  int nonFullFinishCalls = 0;
  final List<ScanRunStatus> finishStatuses = [];

  @override
  Future<void> createScanRun({
    required String scanId,
    required String sourceId,
    required ScanType scanType,
    required int createdAt,
  }) async {}

  @override
  Future<bool> markStarted({
    required String scanId,
    required int startedAt,
  }) async => true;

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
  @override
  Future<SourceAudioFileScanStateRecord?> getScanStateForLocation({
    required String sourceId,
    required String normalizedUri,
  }) async => null;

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
