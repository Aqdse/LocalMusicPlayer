import '../../../core/database/contracts/music_source_repository.dart';
import '../../../core/database/models/music_source_record.dart';
import '../../../core/storage/storage_access.dart';
import '../../../core/storage/storage_access_result.dart';
import '../../../core/storage/storage_resource_ref.dart';

/// Stable reasons why a persisted Source cannot be used for a scan.
enum ScanSourceAccessFailure {
  sourceNotFound,
  sourceDeleted,
  sourceDisabled,
  accessUnavailable,
  accessDenied,
  accessUnknown,
}

/// Result of revalidating a Source immediately before a scan starts/resumes.
final class ScanSourceAccessResult {
  const ScanSourceAccessResult._({
    required this.source,
    required this.resource,
    required this.failure,
  });

  const ScanSourceAccessResult.available({
    required MusicSourceRecord source,
    required StorageResourceRef resource,
  }) : this._(source: source, resource: resource, failure: null);

  const ScanSourceAccessResult.unavailable(ScanSourceAccessFailure failure)
    : this._(source: null, resource: null, failure: failure);

  final MusicSourceRecord? source;
  final StorageResourceRef? resource;
  final ScanSourceAccessFailure? failure;

  bool get isAvailable => failure == null;
}

/// Revalidates the Source record and its Storage permission before scanning.
///
/// The validator fails closed when Storage reports unknown access. Definitive
/// access changes are reflected in the persisted Source status so Source
/// Management and Scanner observe the same state.
final class ScanSourceAccessValidator {
  const ScanSourceAccessValidator({
    required MusicSourceRepository musicSourceRepository,
    required StorageAccess storageAccess,
  }) : _musicSourceRepository = musicSourceRepository,
       _storageAccess = storageAccess;

  final MusicSourceRepository _musicSourceRepository;
  final StorageAccess _storageAccess;

  Future<ScanSourceAccessResult> validate(String sourceId) async {
    final source = await _musicSourceRepository.getById(sourceId);
    if (source == null) {
      return const ScanSourceAccessResult.unavailable(
        ScanSourceAccessFailure.sourceNotFound,
      );
    }
    if (source.isDeleted) {
      return const ScanSourceAccessResult.unavailable(
        ScanSourceAccessFailure.sourceDeleted,
      );
    }
    if (!source.isEnabled) {
      return const ScanSourceAccessResult.unavailable(
        ScanSourceAccessFailure.sourceDisabled,
      );
    }

    final resource = switch (source.sourceType) {
      MusicSourceType.folder => StorageFolderRef(
        locator: source.sourceUri,
        normalizedLocator: source.normalizedSourceUri,
      ),
      MusicSourceType.singleFile => StorageFileRef(
        locator: source.sourceUri,
        normalizedLocator: source.normalizedSourceUri,
      ),
    };

    final access = await _storageAccess.checkAccess(resource);
    final persistedStatus = switch (access.status) {
      StorageAccessStatus.available => MusicSourceAccessStatus.available,
      StorageAccessStatus.unavailable ||
      StorageAccessStatus.notFound => MusicSourceAccessStatus.unavailable,
      StorageAccessStatus.permissionDenied =>
        MusicSourceAccessStatus.permissionDenied,
      StorageAccessStatus.unknown => null,
    };

    if (persistedStatus != null && persistedStatus != source.accessStatus) {
      final updated = await _musicSourceRepository.updateAccessStatus(
        sourceId: sourceId,
        accessStatus: persistedStatus,
      );
      if (!updated) {
        return const ScanSourceAccessResult.unavailable(
          ScanSourceAccessFailure.sourceNotFound,
        );
      }
    }

    return switch (access.status) {
      StorageAccessStatus.available => ScanSourceAccessResult.available(
        source: source,
        resource: resource,
      ),
      StorageAccessStatus.permissionDenied =>
        const ScanSourceAccessResult.unavailable(
          ScanSourceAccessFailure.accessDenied,
        ),
      StorageAccessStatus.unavailable || StorageAccessStatus.notFound =>
        const ScanSourceAccessResult.unavailable(
          ScanSourceAccessFailure.accessUnavailable,
        ),
      StorageAccessStatus.unknown =>
        const ScanSourceAccessResult.unavailable(
          ScanSourceAccessFailure.accessUnknown,
        ),
    };
  }
}
