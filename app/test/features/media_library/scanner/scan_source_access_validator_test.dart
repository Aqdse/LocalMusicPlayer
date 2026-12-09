import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/music_source_repository.dart';
import 'package:local_music_player/core/database/models/music_source_record.dart';
import 'package:local_music_player/core/storage/storage_access.dart';
import 'package:local_music_player/core/storage/storage_access_result.dart';
import 'package:local_music_player/core/storage/storage_resource_ref.dart';
import 'package:local_music_player/features/media_library/scanner/scan_source_access_validator.dart';

void main() {
  group('ScanSourceAccessValidator', () {
    test('returns a folder resource when Source and access are available', () async {
      final repository = _SourceRepository(_source());
      final storage = _StorageAccess(StorageAccessStatus.available);
      final validator = ScanSourceAccessValidator(
        musicSourceRepository: repository,
        storageAccess: storage,
      );

      final result = await validator.validate('source-1');

      expect(result.isAvailable, isTrue);
      expect(result.source?.sourceId, 'source-1');
      expect(result.resource, isA<StorageFolderRef>());
      expect(result.resource?.locator, 'C:/Music');
      expect(repository.updatedStatuses, isEmpty);
      expect(storage.checkedResource, isA<StorageFolderRef>());
    });

    test('uses a file resource for a single-file Source', () async {
      final repository = _SourceRepository(
        _source(sourceType: MusicSourceType.singleFile),
      );
      final validator = ScanSourceAccessValidator(
        musicSourceRepository: repository,
        storageAccess: _StorageAccess(StorageAccessStatus.available),
      );

      final result = await validator.validate('source-1');

      expect(result.isAvailable, isTrue);
      expect(result.resource, isA<StorageFileRef>());
    });

    test('rejects a missing, deleted or disabled Source before Storage access', () async {
      for (final source in <MusicSourceRecord?>[
        null,
        _source(deletedAt: 10),
        _source(isEnabled: false),
      ]) {
        final repository = _SourceRepository(source);
        final storage = _StorageAccess(StorageAccessStatus.available);
        final validator = ScanSourceAccessValidator(
          musicSourceRepository: repository,
          storageAccess: storage,
        );

        final result = await validator.validate('source-1');

        expect(result.isAvailable, isFalse);
        expect(storage.checkedResource, isNull);
        expect(repository.updatedStatuses, isEmpty);
      }
    });

    test('persists unavailable access status', () async {
      final repository = _SourceRepository(_source());
      final validator = ScanSourceAccessValidator(
        musicSourceRepository: repository,
        storageAccess: _StorageAccess(StorageAccessStatus.notFound),
      );

      final result = await validator.validate('source-1');

      expect(result.failure, ScanSourceAccessFailure.accessUnavailable);
      expect(
        repository.updatedStatuses,
        <MusicSourceAccessStatus>[MusicSourceAccessStatus.unavailable],
      );
    });

    test('persists permission-denied status', () async {
      final repository = _SourceRepository(_source());
      final validator = ScanSourceAccessValidator(
        musicSourceRepository: repository,
        storageAccess: _StorageAccess(StorageAccessStatus.permissionDenied),
      );

      final result = await validator.validate('source-1');

      expect(result.failure, ScanSourceAccessFailure.accessDenied);
      expect(
        repository.updatedStatuses,
        <MusicSourceAccessStatus>[MusicSourceAccessStatus.permissionDenied],
      );
    });

    test('restores available status when access becomes available again', () async {
      final repository = _SourceRepository(
        _source(accessStatus: MusicSourceAccessStatus.unavailable),
      );
      final validator = ScanSourceAccessValidator(
        musicSourceRepository: repository,
        storageAccess: _StorageAccess(StorageAccessStatus.available),
      );

      final result = await validator.validate('source-1');

      expect(result.isAvailable, isTrue);
      expect(
        repository.updatedStatuses,
        <MusicSourceAccessStatus>[MusicSourceAccessStatus.available],
      );
    });

    test('fails closed and preserves persisted status for unknown access', () async {
      final repository = _SourceRepository(_source());
      final validator = ScanSourceAccessValidator(
        musicSourceRepository: repository,
        storageAccess: _StorageAccess(StorageAccessStatus.unknown),
      );

      final result = await validator.validate('source-1');

      expect(result.failure, ScanSourceAccessFailure.accessUnknown);
      expect(repository.updatedStatuses, isEmpty);
    });

    test('rejects a Source deleted during access-status update', () async {
      final repository = _SourceRepository(
        _source(),
        updateResult: false,
      );
      final validator = ScanSourceAccessValidator(
        musicSourceRepository: repository,
        storageAccess: _StorageAccess(StorageAccessStatus.permissionDenied),
      );

      final result = await validator.validate('source-1');

      expect(result.failure, ScanSourceAccessFailure.sourceNotFound);
    });
  });
}

MusicSourceRecord _source({
  MusicSourceType sourceType = MusicSourceType.folder,
  MusicSourceAccessStatus accessStatus = MusicSourceAccessStatus.available,
  bool isEnabled = true,
  int? deletedAt,
}) => MusicSourceRecord(
  sourceId: 'source-1',
  sourceUri: sourceType == MusicSourceType.folder ? 'C:/Music' : 'C:/Music/a.mp3',
  normalizedSourceUri: sourceType == MusicSourceType.folder
      ? 'c:/music'
      : 'c:/music/a.mp3',
  displayName: 'Music',
  sourceType: sourceType,
  accessStatus: accessStatus,
  isEnabled: isEnabled,
  platformAccessDataJson: null,
  addedAt: 1,
  deletedAt: deletedAt,
);

final class _SourceRepository implements MusicSourceRepository {
  _SourceRepository(this.record, {this.updateResult = true});

  final MusicSourceRecord? record;
  final bool updateResult;
  final List<MusicSourceAccessStatus> updatedStatuses = <MusicSourceAccessStatus>[];

  @override
  Future<MusicSourceRecord?> getById(String sourceId) async => record;

  @override
  Future<bool> updateAccessStatus({
    required String sourceId,
    required MusicSourceAccessStatus accessStatus,
  }) async {
    updatedStatuses.add(accessStatus);
    return updateResult;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _StorageAccess implements StorageAccess {
  _StorageAccess(this.status);

  final StorageAccessStatus status;
  StorageResourceRef? checkedResource;

  @override
  Future<StorageAccessResult> checkAccess(StorageResourceRef resource) async {
    checkedResource = resource;
    return StorageAccessResult(status: status);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
