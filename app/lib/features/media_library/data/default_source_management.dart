import 'dart:math';

import '../../../core/database/contracts/music_source_repository.dart';
import '../../../core/database/models/music_source_record.dart';
import '../../../core/storage/storage_access_result.dart';
import '../../../core/storage/storage_resource_ref.dart';
import '../../../core/storage/storage_selected_resource.dart';
import '../../../core/storage/storage_service.dart';
import '../domain/source_management.dart';
import '../domain/source_management_models.dart';

/// Default implementation over the public Storage and repository contracts.
class DefaultSourceManagement implements SourceManagement {
  DefaultSourceManagement({
    required MusicSourceRepository musicSourceRepository,
    required StorageService storageService,
    String Function()? sourceIdGenerator,
    int Function()? nowUtcMilliseconds,
  }) : _musicSourceRepository = musicSourceRepository,
       _storageService = storageService,
       _sourceIdGenerator = sourceIdGenerator ?? _createUuidV4,
       _nowUtcMilliseconds =
           nowUtcMilliseconds ?? _currentUtcMilliseconds;

  final MusicSourceRepository _musicSourceRepository;
  final StorageService _storageService;
  final String Function() _sourceIdGenerator;
  final int Function() _nowUtcMilliseconds;

  @override
  Future<List<MediaLibrarySource>> getSources() async {
    final records = await _musicSourceRepository.getActiveSources();
    return records.map(_toModel).toList(growable: false);
  }

  @override
  Future<SourceAddResult> addFolderSource() async {
    final selected = await _storageService.picker.pickFolder();
    if (selected == null) {
      return const SourceAddResult(outcome: SourceAddOutcome.cancelled);
    }
    return _addSelectedResource(selected);
  }

  @override
  Future<SourceAddResult> addSingleFileSource() async {
    final selected = await _storageService.picker.pickSingleFile();
    if (selected == null) {
      return const SourceAddResult(outcome: SourceAddOutcome.cancelled);
    }
    return _addSelectedResource(selected);
  }

  Future<SourceAddResult> _addSelectedResource(
    SelectedStorageResource selected,
  ) async {
    final access = await _storageService.access.checkAccess(selected.resource);
    final accessStatus = _mapAccessStatus(
      access.status,
      fallback: MusicSourceAccessStatus.available,
    );
    final sourceId = _sourceIdGenerator();

    try {
      await _musicSourceRepository.addSource(
        sourceId: sourceId,
        sourceUri: selected.resource.locator,
        normalizedSourceUri: selected.resource.normalizedLocator,
        displayName: selected.displayName,
        sourceType: _sourceTypeForResource(selected.resource),
        accessStatus: accessStatus,
        addedAt: _nowUtcMilliseconds(),
        platformAccessDataJson: selected.platformAccessDataJson,
      );
    } on MusicSourceUriConflictException {
      return const SourceAddResult(outcome: SourceAddOutcome.uriConflict);
    }

    final record = await _musicSourceRepository.getById(sourceId);
    return SourceAddResult(
      outcome: SourceAddOutcome.added,
      source: record == null ? null : _toModel(record),
    );
  }

  @override
  Future<SourceRepickResult> repickSource(String sourceId) async {
    final record = await _activeRecord(sourceId);
    if (record == null) {
      return const SourceRepickResult(
        outcome: SourceRepickOutcome.sourceNotFound,
      );
    }

    final selected = record.sourceType == MusicSourceType.folder
        ? await _storageService.picker.pickFolder()
        : await _storageService.picker.pickSingleFile();

    if (selected == null) {
      return const SourceRepickResult(outcome: SourceRepickOutcome.cancelled);
    }

    final verification = await _storageService.access.verifyRepickedResource(
      previousResource: _resourceForRecord(record),
      selectedResource: selected.resource,
    );

    switch (verification.identity) {
      case StorageResourceIdentity.unknown:
        return const SourceRepickResult(
          outcome: SourceRepickOutcome.identityUnknown,
        );
      case StorageResourceIdentity.confirmed:
        return _updateConfirmedSource(
          record,
          selected,
          verification.selectedResource,
        );
      case StorageResourceIdentity.different:
        final addResult = await _addSelectedResource(
          SelectedStorageResource(
            resource: verification.selectedResource,
            displayName: selected.displayName,
            platformAccessDataJson: selected.platformAccessDataJson,
          ),
        );
        return switch (addResult.outcome) {
          SourceAddOutcome.added => SourceRepickResult(
            outcome: SourceRepickOutcome.addedAsNewSource,
            source: addResult.source,
          ),
          SourceAddOutcome.uriConflict => const SourceRepickResult(
            outcome: SourceRepickOutcome.uriConflict,
          ),
          SourceAddOutcome.cancelled => const SourceRepickResult(
            outcome: SourceRepickOutcome.cancelled,
          ),
        };
    }
  }

  Future<SourceRepickResult> _updateConfirmedSource(
    MusicSourceRecord record,
    SelectedStorageResource selected,
    StorageResourceRef selectedResource,
  ) async {
    final access = await _storageService.access.checkAccess(selectedResource);
    final accessStatus = _mapAccessStatus(
      access.status,
      fallback: record.accessStatus,
    );

    try {
      final updated = await _musicSourceRepository
          .updateSourceLocationAndAccessData(
            sourceId: record.sourceId,
            sourceUri: selectedResource.locator,
            normalizedSourceUri: selectedResource.normalizedLocator,
            displayName: selected.displayName,
            platformAccessDataJson: selected.platformAccessDataJson,
          );

      if (!updated) {
        return const SourceRepickResult(
          outcome: SourceRepickOutcome.sourceNotFound,
        );
      }

      if (accessStatus != record.accessStatus) {
        final statusUpdated = await _musicSourceRepository.updateAccessStatus(
          sourceId: record.sourceId,
          accessStatus: accessStatus,
        );
        if (!statusUpdated) {
          return const SourceRepickResult(
            outcome: SourceRepickOutcome.sourceNotFound,
          );
        }
      }
    } on MusicSourceUriConflictException {
      return const SourceRepickResult(
        outcome: SourceRepickOutcome.uriConflict,
      );
    }

    final updatedRecord = await _activeRecord(record.sourceId);
    return SourceRepickResult(
      outcome: SourceRepickOutcome.updatedExisting,
      source: updatedRecord == null ? null : _toModel(updatedRecord),
    );
  }

  @override
  Future<MediaLibrarySource?> restoreAccess(String sourceId) async {
    final record = await _activeRecord(sourceId);
    if (record == null) {
      return null;
    }

    final result = await _storageService.access.restoreAccess(
      resource: _resourceForRecord(record),
      platformAccessDataJson: record.platformAccessDataJson,
    );
    final accessStatus = _mapAccessStatus(
      result.status,
      fallback: record.accessStatus,
    );

    if (accessStatus != record.accessStatus) {
      final updated = await _musicSourceRepository.updateAccessStatus(
        sourceId: sourceId,
        accessStatus: accessStatus,
      );
      if (!updated) {
        return null;
      }
    }

    final refreshed = await _activeRecord(sourceId);
    return refreshed == null ? null : _toModel(refreshed);
  }

  @override
  Future<bool> setEnabled({
    required String sourceId,
    required bool enabled,
  }) {
    return _musicSourceRepository.setEnabled(
      sourceId: sourceId,
      enabled: enabled,
    );
  }

  @override
  Future<bool> removeSource(String sourceId) {
    return _musicSourceRepository.softDelete(
      sourceId: sourceId,
      deletedAt: _nowUtcMilliseconds(),
    );
  }

  Future<MusicSourceRecord?> _activeRecord(String sourceId) async {
    final record = await _musicSourceRepository.getById(sourceId);
    if (record == null || record.isDeleted) {
      return null;
    }
    return record;
  }

  StorageResourceRef _resourceForRecord(MusicSourceRecord record) {
    return switch (record.sourceType) {
      MusicSourceType.folder => StorageFolderRef(
        locator: record.sourceUri,
        normalizedLocator: record.normalizedSourceUri,
      ),
      MusicSourceType.singleFile => StorageFileRef(
        locator: record.sourceUri,
        normalizedLocator: record.normalizedSourceUri,
      ),
    };
  }

  MusicSourceType _sourceTypeForResource(StorageResourceRef resource) {
    return switch (resource) {
      StorageFolderRef() => MusicSourceType.folder,
      StorageFileRef() => MusicSourceType.singleFile,
    };
  }

  MusicSourceAccessStatus _mapAccessStatus(
    StorageAccessStatus status, {
    required MusicSourceAccessStatus fallback,
  }) {
    return switch (status) {
      StorageAccessStatus.available => MusicSourceAccessStatus.available,
      StorageAccessStatus.unavailable ||
      StorageAccessStatus.notFound => MusicSourceAccessStatus.unavailable,
      StorageAccessStatus.permissionDenied =>
        MusicSourceAccessStatus.permissionDenied,
      StorageAccessStatus.unknown => fallback,
    };
  }

  MediaLibrarySource _toModel(MusicSourceRecord record) {
    return MediaLibrarySource(
      sourceId: record.sourceId,
      sourceUri: record.sourceUri,
      normalizedSourceUri: record.normalizedSourceUri,
      displayName: record.displayName,
      sourceType: switch (record.sourceType) {
        MusicSourceType.folder => MediaLibrarySourceType.folder,
        MusicSourceType.singleFile => MediaLibrarySourceType.singleFile,
      },
      accessStatus: switch (record.accessStatus) {
        MusicSourceAccessStatus.available =>
          MediaLibrarySourceAccessStatus.available,
        MusicSourceAccessStatus.unavailable =>
          MediaLibrarySourceAccessStatus.unavailable,
        MusicSourceAccessStatus.permissionDenied =>
          MediaLibrarySourceAccessStatus.permissionDenied,
      },
      isEnabled: record.isEnabled,
      platformAccessDataJson: record.platformAccessDataJson,
      addedAt: record.addedAt,
    );
  }

  static int _currentUtcMilliseconds() =>
      DateTime.now().toUtc().millisecondsSinceEpoch;

  static String _createUuidV4() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return hex.substring(0, 8) +
        '-' +
        hex.substring(8, 12) +
        '-' +
        hex.substring(12, 16) +
        '-' +
        hex.substring(16, 20) +
        '-' +
        hex.substring(20, 32);
  }
}
