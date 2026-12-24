import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/features/media_library/domain/source_management.dart';
import 'package:local_music_player/features/media_library/domain/source_management_models.dart';
import 'package:local_music_player/features/media_library/scanner/media_library_scanner.dart';
import 'package:local_music_player/features/media_library/scanner/scan_event.dart';
import 'package:local_music_player/features/media_library/scanner/scan_launch_coordinator.dart';
import 'package:local_music_player/features/media_library/scanner/scan_progress.dart';
import 'package:local_music_player/features/media_library/scanner/scan_request.dart';
import 'package:local_music_player/features/media_library/scanner/scan_result.dart';
import 'package:local_music_player/features/media_library/scanner/scan_session.dart';

void main() {
  late _FakeScanner scanner;
  late _FakeSourceManagement sources;
  late ScanLaunchCoordinator coordinator;

  setUp(() {
    scanner = _FakeScanner();
    sources = _FakeSourceManagement();
    coordinator = ScanLaunchCoordinator(scanner: scanner, sourceManagement: sources);
  });
  tearDown(() async => coordinator.dispose());

  test('periodic Full is serialized and never takes over active or paused runs', () async {
    sources.items = [_source('periodic'), _source('paused'),
      _source('disabled', enabled: false)];
    scanner.pausedSources.add('paused');
    Future<bool> launch(String id) => coordinator.startPeriodicFullIfDue(
      id, isDue: () async => true, isSafe: () => true);
    final results = await Future.wait([
      launch('periodic'), launch('periodic'), launch('paused'), launch('disabled'),
    ]);
    expect(results, [true, false, false, false]);
    expect(scanner.started.single.mode, ScanMode.full);
    expect(scanner.sessions.single.cancelled, isFalse);
  });

  test('periodic Full rechecks safety after asynchronous due check', () async {
    sources.items = [_source('safe')];
    var safe = true;
    final started = await coordinator.startPeriodicFullIfDue('safe',
      isSafe: () => safe,
      isDue: () async { safe = false; return true; });
    expect(started, isFalse);
    expect(scanner.started, isEmpty);
  });

  test('periodic Full does not launch when not due or already active', () async {
    sources.items = [_source('active')];
    expect(await coordinator.startPeriodicFullIfDue('active',
      isSafe: () => true, isDue: () async => false), isFalse);
    await coordinator.sourceAddedOrAvailable(sources.items.single);
    expect(await coordinator.startPeriodicFullIfDue('active',
      isSafe: () => true, isDue: () async => true), isFalse);
    expect(scanner.started.single.mode, ScanMode.automatic);
  });

  test('startup scans only enabled Sources with available access', () async {
    sources.items = [_source('ready'), _source('disabled', enabled: false),
      _source('denied', access: MediaLibrarySourceAccessStatus.permissionDenied)];
    await coordinator.startEligibleSources();
    expect(scanner.started.map((request) => request.sourceId), ['ready']);
    expect(scanner.started.single.mode, ScanMode.automatic);
  });

  test('repeated Source events do not create duplicate sessions', () async {
    final source = _source('same');
    await Future.wait([coordinator.sourceAddedOrAvailable(source),
      coordinator.sourceAddedOrAvailable(source), coordinator.sourceAddedOrAvailable(source)]);
    expect(scanner.started, hasLength(1));
  });

  test('paused ScanRun prevents a new automatic launch', () async {
    sources.items = [_source('paused')];
    scanner.pausedSources.add('paused');
    await coordinator.startEligibleSources();
    expect(scanner.started, isEmpty);
  });

  test('manual launch cancels automatic session before starting', () async {
    await coordinator.sourceAddedOrAvailable(_source('priority'));
    final manual = await coordinator.startManual(
      const ScanRequest(sourceId: 'priority', mode: ScanMode.full));
    expect(scanner.sessions.first.cancelled, isTrue);
    expect(scanner.started, hasLength(2));
    expect(scanner.started.last.mode, ScanMode.full);
    expect(scanner.sessions.last, same(manual));
  });

  test('resuming a paused run is serialized against automatic launch', () async {
    scanner.pausedSources.add('resume');
    final resumedFuture = coordinator.resume('resume', 'paused-resume');
    final automaticFuture =
        coordinator.sourceAddedOrAvailable(_source('resume'));
    final resumed = await resumedFuture;
    await automaticFuture;
    expect(coordinator.activeSessionForSource('resume'), same(resumed));
    expect(scanner.started, isEmpty);
    expect(scanner.sessions, hasLength(1));
  });

  test('resume is rejected while another session is active for the Source', () async {
    await coordinator.sourceAddedOrAvailable(_source('already-active'));
    expect(
      () => coordinator.resume('already-active', 'paused-already-active'),
      throwsA(isA<StateError>()),
    );
    expect(scanner.sessions, hasLength(1));
  });

  test('failure for one Source does not prevent other Sources at startup', () async {
    sources.items = [_source('broken'), _source('healthy')];
    scanner.failingPausedQuerySources.add('broken');
    await coordinator.startEligibleSources();
    expect(scanner.started.map((request) => request.sourceId), ['healthy']);
  });

  test('disabling a Source cancels its active session', () async {
    await coordinator.sourceAddedOrAvailable(_source('disable'));
    final session = scanner.sessions.single;
    await coordinator.sourceDisabledOrRemoved('disable');
    expect(session.cancelled, isTrue);
  });

  test('dispose prevents a waiting manual takeover from starting afterward', () async {
    await coordinator.sourceAddedOrAvailable(_source('shutdown'));
    final manualFuture = coordinator.startManual(
      const ScanRequest(sourceId: 'shutdown', mode: ScanMode.full),
    );
    // Attach the matcher before dispose releases the waiting operation; this
    // prevents the expected asynchronous StateError being reported as
    // unhandled by the test zone.
    final manualExpectation =
        expectLater(manualFuture, throwsA(isA<StateError>()));
    await coordinator.dispose();
    await manualExpectation;
    expect(scanner.started, hasLength(1));
  });

  test('dispose cancels sessions owned by the coordinator', () async {
    await coordinator.sourceAddedOrAvailable(_source('dispose'));
    final session = scanner.sessions.single;
    await coordinator.dispose();
    expect(session.cancelled, isTrue);
  });
}

MediaLibrarySource _source(String id, {bool enabled = true,
  MediaLibrarySourceAccessStatus access = MediaLibrarySourceAccessStatus.available}) =>
  MediaLibrarySource(sourceId: id, sourceUri: '/$id', normalizedSourceUri: '/$id',
    displayName: id, sourceType: MediaLibrarySourceType.folder, accessStatus: access,
    isEnabled: enabled, addedAt: 1);

class _FakeSourceManagement implements SourceManagement {
  List<MediaLibrarySource> items = [];
  @override Future<List<MediaLibrarySource>> getSources() async => items;
  @override Future<SourceAddResult> addFolderSource() => throw UnimplementedError();
  @override Future<SourceAddResult> addSingleFileSource() => throw UnimplementedError();
  @override Future<SourceRepickResult> repickSource(String sourceId) => throw UnimplementedError();
  @override Future<MediaLibrarySource?> restoreAccess(String sourceId) => throw UnimplementedError();
  @override Future<bool> setEnabled({required String sourceId, required bool enabled}) => throw UnimplementedError();
  @override Future<bool> removeSource(String sourceId) => throw UnimplementedError();
}

class _FakeScanner implements MediaLibraryScanner {
  final List<ScanRequest> started = [];
  final List<_FakeSession> sessions = [];
  final Set<String> pausedSources = {};
  final Set<String> failingPausedQuerySources = {};
  @override ScanSession start(ScanRequest request) {
    started.add(request);
    final session = _FakeSession(request.sourceId, started.length.toString());
    sessions.add(session);
    return session;
  }
  @override Future<List<ScanProgress>> getPausedRunsForSource(String sourceId) async {
    if (failingPausedQuerySources.contains(sourceId)) throw StateError('query failed');
    return pausedSources.contains(sourceId) ? [ScanProgress(scanId: 'paused-$sourceId',
      sourceId: sourceId, mode: ScanMode.full, status: ScanStatus.paused,
      filesDiscovered: 0, filesNew: 0, filesChanged: 0, errorCount: 0)] : const [];
  }
  @override Future<ScanSession> resume(String scanId) async {
    const prefix = 'paused-';
    if (!scanId.startsWith(prefix)) throw StateError('Unknown paused scan.');
    final sourceId = scanId.substring(prefix.length);
    pausedSources.remove(sourceId);
    final session = _FakeSession(sourceId, scanId);
    sessions.add(session);
    return session;
  }
}

class _FakeSession implements ScanSession {
  _FakeSession(this.sourceId, this.scanId);
  final String sourceId;
  @override final String scanId;
  final Completer<ScanResult> _result = Completer<ScanResult>();
  bool cancelled = false;
  @override Stream<ScanEvent> get events => const Stream.empty();
  @override Future<ScanResult> get result => _result.future;
  @override Future<bool> cancel() async {
    if (cancelled) return false;
    cancelled = true;
    _result.complete(ScanResult(outcome: ScanOutcome.cancelled,
      progress: ScanProgress(scanId: scanId, sourceId: sourceId,
        mode: ScanMode.automatic, status: ScanStatus.cancelled,
        filesDiscovered: 0, filesNew: 0, filesChanged: 0, errorCount: 0), issues: const []));
    return true;
  }
  @override Future<bool> pause() async => false;
}
