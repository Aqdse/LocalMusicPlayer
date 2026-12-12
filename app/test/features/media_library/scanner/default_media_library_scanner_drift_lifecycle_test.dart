import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/audio_file_location_repository.dart';
import 'package:local_music_player/core/database/contracts/audio_file_metadata_repository.dart';
import 'package:local_music_player/core/database/contracts/audio_file_registration_repository.dart';
import 'package:local_music_player/core/database/contracts/audio_file_repository.dart';
import 'package:local_music_player/core/database/contracts/source_audio_files_repository.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/models/audio_file_registration_request.dart';
import 'package:local_music_player/core/database/models/audio_file_registration_result.dart';
import 'package:local_music_player/core/database/models/music_source_record.dart';
import 'package:local_music_player/core/database/models/scan_run_record.dart';
import 'package:local_music_player/core/database/models/source_audio_file_scan_state_record.dart';
import 'package:local_music_player/core/database/repositories/drift_music_source_repository.dart';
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
        sourceAudioFilesRepository: _UnusedSourceAudioFilesRepository(),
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

  @override
  Stream<StorageEnumerationEvent> enumerate(StorageResourceRef resource) {
    enumerationCount++;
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

final class _UnusedProcessor implements AudioFileProcessor {
  const _UnusedProcessor();

  @override
  Future<AudioFileProcessingResult> process(StorageFileEntry entry) async =>
      const AudioFileProcessingResult.unsupported();
}

final class _UnusedSourceAudioFilesRepository
    implements SourceAudioFilesRepository {
  @override
  Future<SourceAudioFileScanStateRecord?> getScanStateForLocation({
    required String sourceId,
    required String normalizedUri,
  }) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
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
