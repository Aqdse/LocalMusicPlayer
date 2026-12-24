import 'dart:async';

import '../../../core/database/contracts/audio_file_location_repository.dart';
import '../../../core/database/contracts/audio_file_metadata_repository.dart';
import '../../../core/database/contracts/audio_file_registration_repository.dart';
import '../../../core/database/contracts/audio_file_repository.dart';
import '../../../core/database/contracts/scan_repository.dart';
import '../../../core/database/contracts/source_audio_files_repository.dart';
import '../../../core/database/models/audio_file_metadata_snapshot.dart';
import '../../../core/database/models/audio_file_record.dart';
import '../../../core/database/models/audio_file_registration_request.dart';
import '../../../core/database/models/audio_file_registration_result.dart';
import '../../../core/database/models/audio_file_technical_snapshot.dart';
import '../../../core/database/models/scan_run_record.dart';
import '../../../core/storage/storage_enumeration_event.dart';
import '../../../core/storage/storage_change_event.dart';
import '../../../core/storage/storage_change_history.dart';
import '../../../core/storage/storage_file_entry.dart';
import '../../../core/storage/storage_resource_ref.dart';
import '../../../core/storage/storage_service.dart';
import '../core/audio_file_processor.dart';
import '../domain/audio_file_processing_result.dart';
import '../domain/audio_file_properties.dart';
import '../domain/audio_track_metadata.dart';
import '../domain/track_identity_resolver.dart';
import 'audio_file_filter.dart';
import 'default_scan_session.dart';
import 'media_library_scanner.dart';
import 'scan_checkpoint_policy.dart';
import 'scan_diagnostic_log.dart';
import 'scan_event.dart';
import 'scan_file_strategy_policy.dart';
import 'scan_progress.dart';
import 'scan_request.dart';
import 'scan_session.dart';
import 'scan_session_lifecycle.dart';
import 'scan_source_access_validator.dart';
import 'scan_strategy_policy.dart';
import 'scan_source_session_registry.dart';
import 'scan_work_scheduler.dart';

/// Coordinates one sequential scan over the public Storage and Database APIs.
///
/// IDs and UTC timestamps are injected so orchestration can be deterministic
/// in tests. This class never accesses Drift, platform paths or UI state.
final class DefaultMediaLibraryScanner implements MediaLibraryScanner {
  DefaultMediaLibraryScanner({
    required StorageService storageService,
    required AudioFileProcessor audioFileProcessor,
    required ScanRepository scanRepository,
    required SourceAudioFilesRepository sourceAudioFilesRepository,
    required AudioFileLocationRepository audioFileLocationRepository,
    required AudioFileRepository audioFileRepository,
    required AudioFileMetadataRepository audioFileMetadataRepository,
    required AudioFileRegistrationRepository audioFileRegistrationRepository,
    required TrackIdentityResolver trackIdentityResolver,
    required ScanSourceAccessValidator sourceAccessValidator,
    required String Function() createId,
    required int Function() nowUtcMilliseconds,
    ScanSourceSessionRegistry? sessionRegistry,
    ScanCheckpointPolicy checkpointPolicy = const ScanCheckpointPolicy(),
    ScanFileStrategyPolicy fileStrategyPolicy = const ScanFileStrategyPolicy(),
    ScanStrategyPolicy strategyPolicy = const ScanStrategyPolicy(),
    ScanWorkScheduler? workScheduler,
    AudioFileFilter audioFileFilter = const AudioFileFilter(),
    Future<ScanDiagnosticLog> Function({required String scanId, required String sourceId, required ScanMode mode})? diagnosticLogFactory,
  }) : _storageService = storageService,
       _changeHistory = StorageChangeHistory(
         storageService is StorageChangeMonitorProvider
             ? (storageService as StorageChangeMonitorProvider).changeMonitor
             : null,
       ),
       _audioFileProcessor = audioFileProcessor,
       _scanRepository = scanRepository,
       _sourceAudioFilesRepository = sourceAudioFilesRepository,
       _audioFileLocationRepository = audioFileLocationRepository,
       _audioFileRepository = audioFileRepository,
       _audioFileMetadataRepository = audioFileMetadataRepository,
       _audioFileRegistrationRepository = audioFileRegistrationRepository,
       _trackIdentityResolver = trackIdentityResolver,
       _sourceAccessValidator = sourceAccessValidator,
       _createId = createId,
       _nowUtcMilliseconds = nowUtcMilliseconds,
       _sessionRegistry = sessionRegistry ?? ScanSourceSessionRegistry(),
       _checkpointPolicy = checkpointPolicy,
       _fileStrategyPolicy = fileStrategyPolicy,
       _strategyPolicy = strategyPolicy,
       _workScheduler = workScheduler ?? DefaultScanWorkScheduler(),
       _audioFileFilter = audioFileFilter,
       _diagnosticLogFactory = diagnosticLogFactory;

  final StorageService _storageService;
  final StorageChangeHistory _changeHistory;
  final AudioFileProcessor _audioFileProcessor;
  final ScanRepository _scanRepository;
  final SourceAudioFilesRepository _sourceAudioFilesRepository;
  final AudioFileLocationRepository _audioFileLocationRepository;
  final AudioFileRepository _audioFileRepository;
  final AudioFileMetadataRepository _audioFileMetadataRepository;
  final AudioFileRegistrationRepository _audioFileRegistrationRepository;
  final TrackIdentityResolver _trackIdentityResolver;
  final ScanSourceAccessValidator _sourceAccessValidator;
  final String Function() _createId;
  final int Function() _nowUtcMilliseconds;
  final ScanSourceSessionRegistry _sessionRegistry;
  final ScanCheckpointPolicy _checkpointPolicy;
  final ScanFileStrategyPolicy _fileStrategyPolicy;
  final ScanStrategyPolicy _strategyPolicy;
  final ScanWorkScheduler _workScheduler;
  final AudioFileFilter _audioFileFilter;
  final Future<ScanDiagnosticLog> Function({required String scanId, required String sourceId, required ScanMode mode})? _diagnosticLogFactory;

  Future<ScanDiagnosticLog?> _openDiagnosticLog(DefaultScanSession session) async {
    final factory = _diagnosticLogFactory;
    if (factory == null) return null;
    try {
      final progress = sessionProgress(session);
      return await factory(scanId: session.scanId, sourceId: progress.sourceId, mode: progress.mode);
    } catch (_) {
      return null;
    }
  }

  @override
  ScanSession start(ScanRequest request) {
    if (request.sourceId.trim().isEmpty) {
      throw ArgumentError.value(request.sourceId, 'request.sourceId');
    }

    final scanId = _createId();
    if (scanId.trim().isEmpty) {
      throw StateError('The Scan ID provider returned an empty identifier.');
    }
    final stopSignal = Completer<void>();
    final session = DefaultScanSession(
      initialProgress: ScanProgress(
        scanId: scanId,
        sourceId: request.sourceId,
        mode: request.mode,
        status: ScanStatus.queued,
        filesDiscovered: 0,
        filesNew: 0,
        filesChanged: 0,
        errorCount: 0,
      ),
      onStopRequested: () {
        if (!stopSignal.isCompleted) stopSignal.complete();
      },
    );

    if (!_sessionRegistry.tryAcquire(
      sourceId: request.sourceId,
      scanId: scanId,
    )) {
      session.addIssue(ScanIssueCode.unexpected);
      session.fail();
      return session;
    }

    unawaited(_runNewScan(request, session, stopSignal));
    return session;
  }

  Future<void> dispose() => _changeHistory.dispose();

  @override
  Future<List<ScanProgress>> getPausedRunsForSource(String sourceId) async {
    if (sourceId.trim().isEmpty) {
      throw ArgumentError.value(sourceId, 'sourceId');
    }

    final runs = await _scanRepository.getRunsForSource(sourceId);
    final pausedRuns = runs
        .where((run) => run.status == ScanRunStatus.paused)
        .toList(growable: true)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return pausedRuns
        .map(
          (run) => ScanProgress(
            scanId: run.scanId,
            sourceId: run.sourceId,
            mode: _toScanMode(run.scanType),
            status: ScanStatus.paused,
            filesDiscovered: run.filesDiscovered,
            filesNew: run.filesNew,
            filesChanged: run.filesChanged,
            errorCount: run.errorCount,
          ),
        )
        .toList(growable: false);
  }

  /// Loads a paused run before creating its session so the first progress
  /// snapshot always contains the real Source ID and persisted counters.
  @override
  Future<ScanSession> resume(String scanId) async {
    if (scanId.trim().isEmpty) {
      throw ArgumentError.value(scanId, 'scanId');
    }

    final run = await _scanRepository.getById(scanId);
    if (run == null || run.status != ScanRunStatus.paused) {
      throw StateError('Only an existing paused ScanRun can be resumed.');
    }

    final stopSignal = Completer<void>();
    final session = DefaultScanSession(
      initialProgress: ScanProgress(
        scanId: run.scanId,
        sourceId: run.sourceId,
        mode: _toScanMode(run.scanType),
        status: ScanStatus.queued,
        // Rehydrated after the repository applies legacy-ledger reconciliation.
        filesDiscovered: 0,
        filesNew: run.filesNew,
        filesChanged: run.filesChanged,
        errorCount: run.errorCount,
      ),
      onStopRequested: () {
        if (!stopSignal.isCompleted) stopSignal.complete();
      },
    );

    if (!_sessionRegistry.tryAcquire(
      sourceId: run.sourceId,
      scanId: run.scanId,
    )) {
      throw StateError('This Source already has an active scan session.');
    }

    unawaited(_runResumedScan(run, session, stopSignal));
    return session;
  }

  Future<void> _runNewScan(
    ScanRequest request,
    DefaultScanSession session,
    Completer<void> stopSignal,
  ) async {
    var runIsRunning = false;
    var selectedMode = request.mode;
    var strategyReason = 'USER_REQUESTED';
    ScanDiagnosticLog? diagnosticLog;
    try {
      final access = await _sourceAccessValidator.validate(request.sourceId);
      if (!access.isAvailable || access.resource == null) {
        _changeHistory.invalidate(request.sourceId);
        session.addIssue(_accessIssue(access.failure));
        if (session.status == ScanStatus.cancelled) {
          await _scanRepository.createScanRun(
            scanId: session.scanId,
            sourceId: request.sourceId,
            scanType: _toScanType(selectedMode),
            createdAt: _nowUtcMilliseconds(),
          );
          final started = await _scanRepository.markStarted(
            scanId: session.scanId,
            startedAt: _nowUtcMilliseconds(),
          );
          if (!started) {
            throw StateError('The cancelled ScanRun could not be started.');
          }
          await _finishQueuedCancellation(session);
        } else {
          session.fail();
        }
        return;
      }
      await _changeHistory.ensureWatching(
        sourceId: request.sourceId,
        resource: access.resource!,
      );
      final baselineGeneration = _changeHistory.beginFullBaseline(request.sourceId);
      if (request.mode == ScanMode.automatic) {
        final sourceState =
            await _scanRepository.getStateForSource(request.sourceId);
        final recentRuns =
            await _scanRepository.getRunsForSource(request.sourceId);
        final decision = _strategyPolicy.decide(
          sourceState: sourceState,
          recentRuns: recentRuns,
          nowUtcMilliseconds: _nowUtcMilliseconds(),
          changeHistoryInvalidated: _changeHistory.isInvalidated(request.sourceId),
        );
        selectedMode = decision.mode;
        strategyReason = decision.reasonCode;
        session.updateMode(selectedMode);
      }
      diagnosticLog = await _openDiagnosticLog(session);
      await diagnosticLog?.write(
        'STRATEGY requested=${request.mode.name} '
        'selected=${selectedMode.name} reason=$strategyReason\n'
        'Source enumeration begins.\n',
      );


      await _scanRepository.createScanRun(
        scanId: session.scanId,
        sourceId: request.sourceId,
        scanType: _toScanType(selectedMode),
        createdAt: _nowUtcMilliseconds(),
      );
      final started = await _scanRepository.markStarted(
        scanId: session.scanId,
        startedAt: _nowUtcMilliseconds(),
      );
      if (!started) {
        throw StateError('The queued ScanRun could not be started.');
      }
      runIsRunning = true;

      if (session.status == ScanStatus.cancelled) {
        await _finishQueuedCancellation(session);
        runIsRunning = false;
        return;
      }
      if (!session.start()) {
        throw StateError('The Scanner session could not enter running state.');
      }

      await _runActiveScan(
        session: session,
        resource: access.resource!,
        stopSignal: stopSignal,
        diagnosticLog: diagnosticLog,
        changeHistoryGeneration: baselineGeneration,
      );
      runIsRunning = false;
    } catch (_) {
      session.addIssue(ScanIssueCode.persistenceFailed);
      if (runIsRunning) {
        await _finishAsFailed(session);
      } else if (session.status == ScanStatus.queued) {
        session.fail();
      }
    } finally {
      if (diagnosticLog != null) {
        try {
          final uniqueTracks = await _scanRepository.countDistinctTracksForScan(
            session.scanId,
          );
          await diagnosticLog.finish(
            sessionProgress(session),
            uniqueTracksRegistered: uniqueTracks,
          );
        } catch (_) {
          // Diagnostic reporting must never change the ScanRun outcome.
        }
      }
      _sessionRegistry.release(
        sourceId: request.sourceId,
        scanId: session.scanId,
      );
    }
  }

  Future<void> _runResumedScan(
    ScanRunRecord run,
    DefaultScanSession session,
    Completer<void> stopSignal,
  ) async {
    var runIsRunning = false;
    ScanDiagnosticLog? diagnosticLog;
    try {
      diagnosticLog = await _openDiagnosticLog(session);
      await diagnosticLog?.write(
        'STRATEGY selected=${sessionProgress(session).mode.name} '
        'reason=RESUME_SAME_SCAN_RUN\n'
        'Resumed scan enumeration begins.\n',
      );
      final access = await _sourceAccessValidator.validate(run.sourceId);
      if (!access.isAvailable || access.resource == null) {
        _changeHistory.invalidate(run.sourceId);
        session.addIssue(_accessIssue(access.failure));
        if (session.status == ScanStatus.cancelled) {
          final finished = await _scanRepository.finishScan(
            scanId: run.scanId,
            status: ScanRunStatus.cancelled,
            finishedAt: _nowUtcMilliseconds(),
          );
          if (!finished ||
              !session.completeQueuedCancellationAfterPersistence()) {
            throw StateError(
              'The cancelled paused ScanRun could not be persisted.',
            );
          }
        } else {
          session.fail();
        }
        return;
      }

      final resumed = await _scanRepository.resumeScan(
        scanId: run.scanId,
        updatedAt: _nowUtcMilliseconds(),
      );
      if (!resumed) {
        throw StateError('The paused ScanRun could not be resumed.');
      }
      runIsRunning = true;

      if (session.status == ScanStatus.cancelled) {
        final finished = await _scanRepository.finishScan(
          scanId: run.scanId,
          status: ScanRunStatus.cancelled,
          finishedAt: _nowUtcMilliseconds(),
        );
        if (!finished) {
          throw StateError('The resumed ScanRun could not be cancelled.');
        }
        session.completeQueuedCancellationAfterPersistence();
        runIsRunning = false;
        return;
      }
      if (!session.start()) {
        throw StateError('The resumed Scanner session could not start.');
      }
      final persistedRun = await _scanRepository.getById(run.scanId);
      if (persistedRun == null) {
        throw StateError('The resumed ScanRun could not be reloaded.');
      }
      session.updateCounters(filesDiscovered: persistedRun.filesDiscovered);

      await _runActiveScan(
        session: session,
        resource: access.resource!,
        stopSignal: stopSignal,
        diagnosticLog: diagnosticLog,
        changeHistoryGeneration: -1,
      );
      runIsRunning = false;
    } catch (_) {
      session.addIssue(ScanIssueCode.persistenceFailed);
      if (runIsRunning) {
        await _finishAsFailed(session);
      } else if (session.status == ScanStatus.queued) {
        session.fail();
      }
    } finally {
      if (diagnosticLog != null) {
        try {
          final uniqueTracks = await _scanRepository.countDistinctTracksForScan(
            session.scanId,
          );
          await diagnosticLog.finish(
            sessionProgress(session),
            uniqueTracksRegistered: uniqueTracks,
          );
        } catch (_) {
          // Diagnostic reporting must never change the ScanRun outcome.
        }
      }
      _sessionRegistry.release(sourceId: run.sourceId, scanId: run.scanId);
    }
  }

  Future<void> _finishQueuedCancellation(DefaultScanSession session) async {
    final finished = await _scanRepository.finishScan(
      scanId: session.scanId,
      status: ScanRunStatus.cancelled,
      finishedAt: _nowUtcMilliseconds(),
    );
    if (!finished || !session.completeQueuedCancellationAfterPersistence()) {
      throw StateError('Queued cancellation could not be persisted.');
    }
  }

  Future<void> _runActiveScan({
    required DefaultScanSession session,
    required StorageResourceRef resource,
    required Completer<void> stopSignal,
    ScanDiagnosticLog? diagnosticLog,
    required int changeHistoryGeneration,
  }) async {
    try {
      final enumeration = await _consumeEnumeration(
        session: session,
        resource: resource,
        stopSignal: stopSignal,
        diagnosticLog: diagnosticLog,
      );
      await diagnosticLog?.write(
        'ENUMERATION coverage=${enumeration.coverage?.name ?? 'missing'} '
        'endedNormally=${enumeration.endedNormally}\n',
      );

      if (session.requestedStop != null) {
        await _persistRequestedStop(session);
        return;
      }

      if (!enumeration.endedNormally || enumeration.coverage == null) {
        await diagnosticLog?.write(
          'RECONCILIATION eligible=false reason=ENUMERATION_NOT_COMPLETE\n',
        );
        await _recordError(session, ScanIssueCode.enumerationFailed);
        await _finishAsFailed(session);
        return;
      }

      if (enumeration.coverage != StorageEnumerationCoverage.complete) {
        final code = enumeration.coverage == StorageEnumerationCoverage.partial
            ? ScanIssueCode.enumerationPartial
            : ScanIssueCode.enumerationFailed;
        if (sessionProgress(session).errorCount == 0) {
          await _recordError(session, code);
        } else {
          session.addIssue(code);
        }
        await diagnosticLog?.write(
          'RECONCILIATION eligible=false reason=ENUMERATION_${code.name.toUpperCase()}\n',
        );
        await _finishAsFailed(session);
        return;
      }

      final access = await _sourceAccessValidator.validate(
        sessionProgress(session).sourceId,
      );
      if (!access.isAvailable) {
        _changeHistory.invalidate(sessionProgress(session).sourceId);
        await diagnosticLog?.write(
          'RECONCILIATION eligible=false reason=SOURCE_ACCESS_LOST\n',
        );
        await _recordError(session, _accessIssue(access.failure));
        await _finishAsFailed(session);
        return;
      }
      if (session.requestedStop != null) {
        await _persistRequestedStop(session);
        return;
      }

      final progress = sessionProgress(session);
      session.closeStopRequests();
      if (progress.mode == ScanMode.full) {
        await diagnosticLog?.write(
          'RECONCILIATION eligible=true action=FULL_FINALIZATION\n',
        );
        final completed = await _scanRepository.finishSuccessfulFullScan(
          scanId: session.scanId,
          coverageComplete: true,
          finishedAt: _nowUtcMilliseconds(),
        );
        if (!completed) {
          await diagnosticLog?.write(
            'RECONCILIATION result=blocked reason=DATABASE_GUARD_REJECTED\n',
          );
          session.addIssue(ScanIssueCode.persistenceFailed);
          await _finishAsFailed(session);
          return;
        }
        await diagnosticLog?.write('RECONCILIATION result=completed\n');
      } else {
        await diagnosticLog?.write(
          'RECONCILIATION eligible=false reason=NON_FULL_STRATEGY\n',
        );
        final completed = await _scanRepository.finishNonFullScan(
          scanId: session.scanId,
          finishedAt: _nowUtcMilliseconds(),
        );
        if (!completed) {
          session.addIssue(ScanIssueCode.persistenceFailed);
          await _finishAsFailed(session);
          return;
        }
      }

      if (!session.completeSuccessfully()) {
        throw StateError('The Scanner session could not complete.');
      }
      if (progress.mode == ScanMode.full) {
        _changeHistory.completeFullBaseline(
          progress.sourceId,
          changeHistoryGeneration,
        );
      }
    } catch (_) {
      if (session.requestedStop != null) {
        await _persistRequestedStop(session);
      } else if (session.status == ScanStatus.running) {
        session.addIssue(ScanIssueCode.unexpected);
        await _finishAsFailed(session);
      }
    }
  }

  Future<_EnumerationResult> _consumeEnumeration({
    required DefaultScanSession session,
    required StorageResourceRef resource,
    required Completer<void> stopSignal,
    ScanDiagnosticLog? diagnosticLog,
  }) async {
    final iterator = StreamIterator<StorageEnumerationEvent>(
      _storageService.reader.enumerate(resource),
    );
    StorageEnumerationCoverage? finalCoverage;
    StorageFileEntry? pendingEntry;
    var pendingMetadataError = false;
    var endedNormally = false;
    var terminalSeen = false;
    var subtreeErrorSeen = false;

    Future<void> flushPendingEntry() async {
      final entry = pendingEntry;
      if (entry == null) return;
      final hasMetadataError = pendingMetadataError;
      pendingEntry = null;
      pendingMetadataError = false;

      if (_audioFileFilter.supports(entry)) {
        await _processEntry(
          session,
          entry,
          stopSignal: stopSignal,
          storageMetadataFailed: hasMetadataError,
          diagnosticLog: diagnosticLog,
        );
      } else {
        await diagnosticLog?.recordFile(_diagnosticPath(entry), status: 'SKIP', details: 'FILTER=REJECT; REASON=UNSUPPORTED_EXTENSION');
        if (hasMetadataError) {
          await _recordError(session, ScanIssueCode.fileMetadataUnavailable);
        }
      }
    }

    try {
      while (session.requestedStop == null) {
        final hasNext = await Future.any<bool>([
          iterator.moveNext(),
          stopSignal.future.then((_) => false),
        ]);
        if (!hasNext) {
          endedNormally = session.requestedStop == null;
          if (endedNormally) await flushPendingEntry();
          break;
        }

        final event = iterator.current;
        if (terminalSeen) {
          throw StateError(
            'Storage emitted an event after its terminal event.',
          );
        }

        switch (event) {
          case StorageFileDiscovered(:final entry):
            await flushPendingEntry();
            pendingEntry = entry;
            break;
          case StorageFileMetadataError(:final file):
            await diagnosticLog?.recordIssue(
              'FILE_METADATA reason=STORAGE_METADATA_UNAVAILABLE',
            );
            if (pendingEntry != null &&
                pendingEntry!.resource.normalizedLocator ==
                    file.normalizedLocator) {
              pendingMetadataError = true;
            } else {
              await flushPendingEntry();
              await _recordError(
                session,
                ScanIssueCode.fileMetadataUnavailable,
              );
            }
            break;
          case StorageSubtreeError():
            await flushPendingEntry();
            await diagnosticLog?.recordIssue(
              'ENUMERATION reason=SUBTREE_ACCESS_FAILED',
            );
            subtreeErrorSeen = true;
            await _recordError(session, ScanIssueCode.enumerationPartial);
            break;
          case StorageEnumerationFinished(:final coverage):
            await flushPendingEntry();
            terminalSeen = true;
            finalCoverage = coverage;
            break;
        }
      }
    } finally {
      await iterator.cancel();
    }

    final effectiveCoverage = subtreeErrorSeen &&
            finalCoverage == StorageEnumerationCoverage.complete
        ? StorageEnumerationCoverage.partial
        : finalCoverage;

    return _EnumerationResult(
      coverage: effectiveCoverage,
      endedNormally: endedNormally && terminalSeen,
    );
  }

  Future<void> _processEntry(
    DefaultScanSession session,
    StorageFileEntry entry, {
    required Completer<void> stopSignal,
    bool storageMetadataFailed = false,
    ScanDiagnosticLog? diagnosticLog,
  }) async {
    final current = sessionProgress(session);
    final observedAt = _nowUtcMilliseconds();
    final observationRecorded = await _sourceAudioFilesRepository
        .markDiscovered(
      scanId: session.scanId,
      sourceId: current.sourceId,
      normalizedUri: entry.resource.normalizedLocator,
      observedAt: observedAt,
    );
    if (!observationRecorded) {
      throw StateError(
        'The discovered file observation could not be persisted.',
      );
    }

    final checkpoint = await _sourceAudioFilesRepository
        .getScanStateForLocation(
          sourceId: current.sourceId,
          normalizedUri: entry.resource.normalizedLocator,
        );

    // Discovery accounting is independent from successful processing
    // checkpoints. The persistent ledger makes this idempotent across retries
    // and resumed enumeration attempts, including files whose processing failed.
    final discoveredCount = await _scanRepository.recordDiscoveredLocation(
      scanId: session.scanId,
      normalizedUri: entry.resource.normalizedLocator,
      discoveredAt: observedAt,
    );
    if (discoveredCount == null) {
      throw StateError('The discovered location could not be counted for a running ScanRun.');
    }
    session.updateCounters(filesDiscovered: discoveredCount);

    final strategyDecision = _fileStrategyPolicy.decide(
      mode: current.mode,
      entry: entry,
      knownState: checkpoint,
    );
    switch (strategyDecision) {
      case ScanFileDecision.skipKnownLight:
        await diagnosticLog?.recordFile(
          _diagnosticPath(entry),
          status: 'SKIP',
          details: 'FILTER=ACCEPT; PROCESS=SKIPPED_KNOWN_LIGHT',
        );
        return;
      case ScanFileDecision.skipKnownUnchangedIncremental:
        await diagnosticLog?.recordFile(
          _diagnosticPath(entry),
          status: 'SKIP',
          details: 'FILTER=ACCEPT; PROCESS=SKIPPED_UNCHANGED_INCREMENTAL',
        );
        return;
      case ScanFileDecision.process:
        break;
    }

    // Same-run checkpoints are a separate resume optimization. They never
    // authorize skipping a file in a new ScanRun.
    if (_checkpointPolicy.shouldSkip(
      scanId: session.scanId,
      entry: entry,
      checkpoint: checkpoint,
    )) {
      await diagnosticLog?.recordFile(
        _diagnosticPath(entry),
        status: 'CHECKPOINT',
        details: 'FILTER=ACCEPT; PROCESS=SKIPPED_UNCHANGED_RESUME_CHECKPOINT',
      );
      return;
    }

    if (!session.beginFileOperation()) return;
    try {
      AudioFileProcessingResult processing;
      final workLease = await _workScheduler.acquire(
        shouldStop: () => session.requestedStop != null,
        stopSignal: stopSignal.future,
        onDiagnostic: (message) async {
          await diagnosticLog?.write('$message\n');
        },
      );
      if (workLease == null) return;
      try {
        try {
          processing = await _audioFileProcessor.process(entry);
        } catch (_) {
          processing = const AudioFileProcessingResult.failed(
            failure: AudioFileProcessingFailure.unknown,
          );
        }
      } finally {
        workLease.release();
      }

      if (processing.isUnsupported) {
        await diagnosticLog?.recordFile(_diagnosticPath(entry), status: 'UNSUPPORTED', details: 'FILTER=ACCEPT; PROCESS=UNSUPPORTED_CONTENTS');
        if (storageMetadataFailed) {
          await _recordError(session, ScanIssueCode.fileMetadataUnavailable);
        }
        return;
      }

      final existingLocation = await _audioFileLocationRepository
          .getCurrentLocationByNormalizedUri(entry.resource.normalizedLocator);
      final existingAudioFile = existingLocation == null
          ? null
          : await _audioFileRepository.getById(existingLocation.audioFileId);
      if (existingLocation != null && existingAudioFile == null) {
        throw StateError('Current Location references a missing Audio File.');
      }

      final audioFileId = existingLocation == null
          ? _createId()
          : existingLocation.audioFileId;
      final now = _nowUtcMilliseconds();
      final metadataRecord = existingAudioFile == null
          ? null
          : await _audioFileMetadataRepository.getByAudioFileId(audioFileId);

      final technical = _technicalSnapshot(
        entry: entry,
        properties: processing.technicalProperties,
        existing: existingAudioFile,
      );
      final metadata = processing.metadata == null
          ? null
          : _metadataSnapshot(
              metadata: processing.metadata!,
              existingExtraJson: metadataRecord?.extraMetadataJson,
              readAt: now,
            );

      final processingCompleted = processing.isCompleted && !storageMetadataFailed;
      TrackIdentityDecision? trackDecision;
      if (processingCompleted) {
        try {
          trackDecision = await _trackIdentityResolver.resolve(
            existingTrackId: existingAudioFile?.trackId,
          );
          if (trackDecision.trackId.trim().isEmpty) {
            throw StateError('Identity Resolver returned an empty Track ID.');
          }
        } catch (error) {
          await diagnosticLog?.recordIssue(
            'TRACK_IDENTITY failureType=${error.runtimeType}',
          );
          await _recordError(session, ScanIssueCode.trackIdentityFailed);
        }
      }

      final registration = await _audioFileRegistrationRepository.registerFile(
        AudioFileRegistrationRequest(
          audioFileId: audioFileId,
          sourceId: current.sourceId,
          scanId: session.scanId,
          locationUri: entry.resource.locator,
          normalizedUri: entry.resource.normalizedLocator,
          expectedCurrentLocationId: existingLocation?.locationId,
          newLocationId: existingLocation == null ? _createId() : null,
          relativePath: entry.relativePath,
          observedAt: observedAt,
          updatedAt: now,
          technicalSnapshot: technical,
          metadataSnapshot: metadata,
          processingCompleted: processingCompleted && trackDecision != null,
          trackId: trackDecision?.trackId,
          createTrack: trackDecision?.createTrack ?? false,
        ),
      );

      switch (registration) {
        case AudioFileRegistrationSuccess(:final audioFileCreated):
          final latest = sessionProgress(session);
          session.updateCounters(
            filesNew: latest.filesNew + (audioFileCreated ? 1 : 0),
            filesChanged: latest.filesChanged + (audioFileCreated ? 0 : 1),
          );
          break;
        case AudioFileRegistrationRejected(:final reason):
          await diagnosticLog?.recordIssue('REGISTER_REJECTED path=${_diagnosticPath(entry)} reason=${reason.name}');
          await _recordError(session, ScanIssueCode.registrationRejected);
          break;
        case AudioFileRegistrationConflict(:final reason):
          await diagnosticLog?.recordIssue('REGISTER_CONFLICT path=${_diagnosticPath(entry)} reason=${reason.name}');
          await _recordError(session, ScanIssueCode.registrationConflict);
          break;
        case AudioFileRegistrationFailure(:final reason, :final correlationId):
          await diagnosticLog?.recordIssue('REGISTER_FAILURE path=${_diagnosticPath(entry)} reason=${reason.name} correlationId=$correlationId');
          await _recordError(session, ScanIssueCode.persistenceFailed);
          break;
      }

      if (processing.hasFailed) {
        await _recordError(session, ScanIssueCode.fileProcessingFailed);
      }
      if (storageMetadataFailed) {
        await _recordError(session, ScanIssueCode.fileMetadataUnavailable);
      }
      final processingDetails = processing.hasFailed
          ? 'PROCESS=FAILED failure=${processing.failure?.name}'
          : 'PROCESS=OK';
      final registrationDetails = switch (registration) {
        AudioFileRegistrationSuccess() => 'REGISTER=SUCCESS',
        AudioFileRegistrationRejected(:final reason) => 'REGISTER=REJECTED reason=${reason.name}',
        AudioFileRegistrationConflict(:final reason) => 'REGISTER=CONFLICT reason=${reason.name}',
        AudioFileRegistrationFailure(:final reason) => 'REGISTER=FAILURE reason=${reason.name}',
      };
      final metadataDetails = storageMetadataFailed ? ' STORAGE_METADATA=FAILED' : '';
      final hasFileError = processing.hasFailed || storageMetadataFailed || registration is! AudioFileRegistrationSuccess;
      await diagnosticLog?.recordFile(
        _diagnosticPath(entry),
        status: hasFileError ? 'ERROR' : 'OK',
        details: 'FILTER=ACCEPT; $processingDetails; $registrationDetails$metadataDetails; SIZE=${entry.sizeBytes ?? 'unknown'}',
      );
      await _persistProgress(session);
    } catch (error) {
      await diagnosticLog?.recordIssue(
        'UNEXPECTED_FILE_ERROR failureType=${error.runtimeType}',
      );
      rethrow;
    } finally {
      session.endFileOperation();
    }
  }

  String _diagnosticPath(StorageFileEntry entry) {
    final relativePath = entry.relativePath;
    if (relativePath == null || relativePath.trim().isEmpty) {
      return entry.displayName;
    }
    if (RegExp(
      r'^(?:[a-zA-Z]:[\\/]|[\\/]{2}|[a-zA-Z][a-zA-Z0-9+.-]*://)',
    ).hasMatch(relativePath)) {
      return entry.displayName;
    }
    return relativePath;
  }

  AudioFileTechnicalSnapshot _technicalSnapshot({
    required StorageFileEntry entry,
    required AudioFileProperties? properties,
    required AudioFileRecord? existing,
  }) {
    final extensionStart = entry.displayName.lastIndexOf('.');
    final extension = extensionStart < 0
        ? null
        : entry.displayName.substring(extensionStart + 1).toLowerCase();
    return AudioFileTechnicalSnapshot(
      fileSize: entry.sizeBytes ?? existing?.fileSize,
      modifiedAt: entry.modifiedAt ?? existing?.modifiedAt,
      format: existing?.format ?? extension,
      codec: existing?.codec,
      durationMs: properties?.duration?.inMilliseconds ?? existing?.durationMs,
      bitrate: properties?.bitrate ?? existing?.bitrate,
      sampleRate: properties?.sampleRate ?? existing?.sampleRate,
      channels: existing?.channels,
      bitDepth: existing?.bitDepth,
    );
  }

  AudioFileMetadataSnapshot _metadataSnapshot({
    required AudioTrackMetadata metadata,
    required String? existingExtraJson,
    required int readAt,
  }) {
    return AudioFileMetadataSnapshot(
      title: metadata.title,
      artist: metadata.artist,
      album: metadata.album,
      trackNumber: metadata.trackNumber,
      trackTotal: metadata.trackTotal,
      year: metadata.year,
      extraMetadataJson: existingExtraJson,
      readAt: readAt,
    );
  }

  Future<void> _recordError(
    DefaultScanSession session,
    ScanIssueCode code,
  ) async {
    session.addIssue(code);
    final progress = sessionProgress(session);
    session.updateCounters(errorCount: progress.errorCount + 1);
    await _persistProgress(session);
  }

  Future<void> _persistProgress(DefaultScanSession session) async {
    final progress = sessionProgress(session);
    final updated = await _scanRepository.updateProgress(
      scanId: progress.scanId,
      filesDiscovered: progress.filesDiscovered,
      filesNew: progress.filesNew,
      filesChanged: progress.filesChanged,
      errorCount: progress.errorCount,
      updatedAt: _nowUtcMilliseconds(),
    );
    if (!updated) {
      throw StateError('Scan progress could not be persisted while running.');
    }
  }

  Future<void> _persistRequestedStop(DefaultScanSession session) async {
    final requested = session.requestedStop;
    if (requested == null) return;

    final persisted = requested == ScanStopRequest.pause
        ? await _scanRepository.pauseScan(
            scanId: session.scanId,
            updatedAt: _nowUtcMilliseconds(),
          )
        : await _scanRepository.finishScan(
            scanId: session.scanId,
            status: ScanRunStatus.cancelled,
            finishedAt: _nowUtcMilliseconds(),
          );
    if (!persisted || !session.completeRequestedStopAfterPersistence()) {
      throw StateError('Requested Scanner stop could not be persisted.');
    }
  }

  Future<void> _finishAsFailed(DefaultScanSession session) async {
    session.closeStopRequests();
    final finished = await _scanRepository.finishScan(
      scanId: session.scanId,
      status: ScanRunStatus.failed,
      finishedAt: _nowUtcMilliseconds(),
    );
    if (!finished) {
      throw StateError('The ScanRun could not be marked failed.');
    }
    if (!session.fail()) {
      throw StateError('The Scanner session could not enter failed state.');
    }
  }

  ScanIssueCode _accessIssue(ScanSourceAccessFailure? failure) {
    return switch (failure) {
      ScanSourceAccessFailure.accessDenied => ScanIssueCode.accessDenied,
      ScanSourceAccessFailure.accessUnavailable ||
      ScanSourceAccessFailure.accessUnknown ||
      ScanSourceAccessFailure.sourceNotFound ||
      ScanSourceAccessFailure.sourceDeleted ||
      ScanSourceAccessFailure.sourceDisabled ||
      null => ScanIssueCode.sourceUnavailable,
    };
  }

  ScanType _toScanType(ScanMode mode) => switch (mode) {
    ScanMode.automatic => throw StateError(
      'Automatic ScanMode must be resolved before persistence.',
    ),
    ScanMode.light => ScanType.light,
    ScanMode.incremental => ScanType.incremental,
    ScanMode.full => ScanType.full,
  };

  ScanMode _toScanMode(ScanType type) => switch (type) {
    ScanType.light => ScanMode.light,
    ScanType.incremental => ScanMode.incremental,
    ScanType.full => ScanMode.full,
  };
}

ScanProgress sessionProgress(DefaultScanSession session) => session.progress;

final class _EnumerationResult {
  const _EnumerationResult({
    required this.coverage,
    required this.endedNormally,
  });

  final StorageEnumerationCoverage? coverage;
  final bool endedNormally;
}
