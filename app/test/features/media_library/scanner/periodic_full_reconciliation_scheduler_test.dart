import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/scan_repository.dart';
import 'package:local_music_player/core/database/models/source_scan_state_record.dart';
import 'package:local_music_player/core/database/models/scan_run_record.dart';
import 'package:local_music_player/features/media_library/domain/source_management.dart';
import 'package:local_music_player/features/media_library/domain/source_management_models.dart';
import 'package:local_music_player/features/media_library/scanner/media_library_scanner.dart';
import 'package:local_music_player/features/media_library/scanner/periodic_full_reconciliation_scheduler.dart';
import 'package:local_music_player/features/media_library/scanner/scan_launch_coordinator.dart';
import 'package:local_music_player/features/media_library/scanner/scan_progress.dart';
import 'package:local_music_player/features/media_library/scanner/scan_request.dart';
import 'package:local_music_player/features/media_library/scanner/scan_session.dart';

void main() {
  late _Sources sources;
  late _Repository repository;
  late _Scanner scanner;
  late ScanLaunchCoordinator coordinator;
  late PeriodicFullReconciliationScheduler scheduler;
  late bool critical;
  const day = 86400000;
  const now = 40 * day;
  setUp(() {
    critical = false;
    sources = _Sources();
    repository = _Repository();
    scanner = _Scanner();
    coordinator = ScanLaunchCoordinator(scanner: scanner, sourceManagement: sources);
    scheduler = PeriodicFullReconciliationScheduler(
      sources: sources, repository: repository, coordinator: coordinator,
      nowUtcMilliseconds: () => now, isPlaybackCritical: () => critical);
  });
  tearDown(() async {
    await scheduler.dispose();
    await coordinator.dispose();
  });
  test('due baseline launches Full once', () async {
    repository.lastFull = now - 30 * day;
    await scheduler.tick();
    await scheduler.tick();
    expect(scanner.started.map((r) => r.mode), [ScanMode.full]);
  });
  test('fresh and missing baselines left to startup policy', () async {
    repository.lastFull = now - 29 * day;
    await scheduler.tick();
    repository.lastFull = null;
    await scheduler.tick();
    expect(scanner.started, isEmpty);
  });
  test('critical playback defers until later tick', () async {
    repository.lastFull = now - 30 * day;
    critical = true;
    await scheduler.tick();
    expect(scanner.started, isEmpty);
    critical = false;
    await scheduler.tick();
    expect(scanner.started.single.mode, ScanMode.full);
  });
  test('disposed scheduler cannot launch', () async {
    repository.lastFull = now - 30 * day;
    await scheduler.dispose();
    await scheduler.tick();
    expect(scanner.started, isEmpty);
  });
  test('disabled source skipped', () async {
    repository.lastFull = now - 30 * day;
    sources.enabled = false;
    await scheduler.tick();
    expect(scanner.started, isEmpty);
  });
}
class _Sources implements SourceManagement {
  bool enabled = true;
  @override
  Future<List<MediaLibrarySource>> getSources() async => [
    MediaLibrarySource(sourceId: 'source', sourceUri: '/source',
      normalizedSourceUri: '/source', displayName: 'source',
      sourceType: MediaLibrarySourceType.folder,
      accessStatus: MediaLibrarySourceAccessStatus.available,
      isEnabled: enabled, addedAt: 1),
  ];
  @override dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}
class _Repository implements ScanRepository {
  int? lastFull;
  @override
  Future<SourceScanStateRecord?> getStateForSource(String id) async =>
      SourceScanStateRecord(sourceId: id, lastLightCheckAt: null,
        lastSuccessfulScanAt: null, lastFullScanAt: lastFull,
        lastScanId: null, resumeCheckpoint: null);
  @override
  Future<List<ScanRunRecord>> getRunsForSource(String id) async => [];
  @override dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}
class _Scanner implements MediaLibraryScanner {
  final started = <ScanRequest>[];
  @override
  ScanSession start(ScanRequest request) {
    started.add(request);
    return _Session();
  }
  @override
  Future<List<ScanProgress>> getPausedRunsForSource(String id) async => [];
  @override dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}
class _Session implements ScanSession {
  final _result = Completer<Never>();
  @override dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
  @override Future<Never> get result => _result.future;
  @override Future<bool> cancel() async {
    if (!_result.isCompleted) _result.completeError(StateError('cancelled'));
    return true;
  }
}
