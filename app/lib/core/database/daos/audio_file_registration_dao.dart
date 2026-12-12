import 'package:drift/drift.dart';

import '../database.dart';
import '../models/audio_file_registration_request.dart';
import '../models/audio_file_registration_result.dart';

/// Performs the multi-row Scanner registration inside one database transaction.
///
/// This DAO deliberately does not call other DAOs whose public methods open
/// their own transactions. The transaction boundary belongs to this operation.
class AudioFileRegistrationDao extends DatabaseAccessor<AppDatabase> {
  AudioFileRegistrationDao(super.attachedDatabase);

  Future<AudioFileRegistrationResult> registerFile(
    AudioFileRegistrationRequest request,
  ) {
    final invalidRequest = _validateRequest(request);
    if (invalidRequest != null) {
      return Future.value(invalidRequest);
    }

    return attachedDatabase.transaction(() async {
      final source =
          await (attachedDatabase.select(attachedDatabase.musicSources)
                ..where((row) => row.sourceId.equals(request.sourceId)))
              .getSingleOrNull();

      if (source == null) {
        return _rejected(
          AudioFileRegistrationRejectionReason.sourceNotFound,
          request,
        );
      }
      if (source.deletedAt != null) {
        return _rejected(
          AudioFileRegistrationRejectionReason.sourceDeleted,
          request,
        );
      }
      if (source.accessStatus != 'available') {
        return _rejected(
          AudioFileRegistrationRejectionReason.sourceUnavailable,
          request,
        );
      }

      final scan =
          await (attachedDatabase.select(attachedDatabase.sourceScanRuns)
                ..where((row) => row.scanId.equals(request.scanId)))
              .getSingleOrNull();

      if (scan == null) {
        return _rejected(
          AudioFileRegistrationRejectionReason.scanNotFound,
          request,
        );
      }
      if (scan.sourceId != request.sourceId) {
        return _rejected(
          AudioFileRegistrationRejectionReason.scanSourceMismatch,
          request,
        );
      }
      if (scan.status != 'running') {
        return _rejected(
          AudioFileRegistrationRejectionReason.scanNotRunning,
          request,
        );
      }

      final audioFile =
          await (attachedDatabase.select(attachedDatabase.audioFiles)
                ..where(
                  (row) => row.audioFileId.equals(request.audioFileId),
                ))
              .getSingleOrNull();

      final currentLocation = audioFile == null
          ? null
          : await (attachedDatabase.select(
                attachedDatabase.audioFileLocations,
              )..where(
                (row) =>
                    row.audioFileId.equals(request.audioFileId) &
                    row.isCurrent.equals(1),
              ))
              .getSingleOrNull();

      final actualLocationId = currentLocation?.locationId;
      if (actualLocationId != request.expectedCurrentLocationId) {
        return AudioFileRegistrationConflict(
          reason: AudioFileRegistrationConflictReason.currentLocationChanged,
          audioFileId: request.audioFileId,
          expectedCurrentLocationId: request.expectedCurrentLocationId,
          actualCurrentLocationId: actualLocationId,
        );
      }

      if (currentLocation != null &&
          request.observedAt < currentLocation.validFrom) {
        return _rejected(
          AudioFileRegistrationRejectionReason.observationTooEarly,
          request,
          referenceTimestamp: currentLocation.validFrom,
        );
      }

      final uriOwner =
          await (attachedDatabase.select(attachedDatabase.audioFileLocations)
                ..where(
                  (row) =>
                      row.normalizedUri.equals(request.normalizedUri) &
                      row.isCurrent.equals(1),
                ))
              .getSingleOrNull();

      if (uriOwner != null &&
          uriOwner.audioFileId != request.audioFileId) {
        return AudioFileRegistrationConflict(
          reason:
              AudioFileRegistrationConflictReason
                  .normalizedUriOwnedByAnotherAudioFile,
          audioFileId: request.audioFileId,
          ownerAudioFileId: uriOwner.audioFileId,
        );
      }

      final locationAction = currentLocation == null
          ? AudioFileRegistrationLocationAction.created
          : currentLocation.normalizedUri == request.normalizedUri
          ? AudioFileRegistrationLocationAction.reused
          : AudioFileRegistrationLocationAction.moved;

      if (locationAction != AudioFileRegistrationLocationAction.reused &&
          (request.newLocationId == null ||
              request.newLocationId!.trim().isEmpty)) {
        return _rejected(
          AudioFileRegistrationRejectionReason.invalidRequest,
          request,
        );
      }

      final resolvedLocationId =
          locationAction == AudioFileRegistrationLocationAction.reused
          ? currentLocation!.locationId
          : request.newLocationId!;

      if (locationAction != AudioFileRegistrationLocationAction.reused) {
        final occupiedLocationId =
            await (attachedDatabase.select(
              attachedDatabase.audioFileLocations,
            )..where(
              (row) => row.locationId.equals(resolvedLocationId),
            )).getSingleOrNull();
        if (occupiedLocationId != null) {
          return AudioFileRegistrationConflict(
            reason: AudioFileRegistrationConflictReason.locationIdCollision,
            audioFileId: request.audioFileId,
          );
        }
      }

      final existingAssociation =
          await (attachedDatabase.select(attachedDatabase.sourceAudioFiles)
                ..where(
                  (row) =>
                      row.sourceId.equals(request.sourceId) &
                      row.locationId.equals(resolvedLocationId),
                ))
              .getSingleOrNull();

      if (existingAssociation != null &&
          existingAssociation.audioFileId != request.audioFileId) {
        return AudioFileRegistrationConflict(
          reason:
              AudioFileRegistrationConflictReason.sourceAssociationMismatch,
          audioFileId: request.audioFileId,
        );
      }

      if (existingAssociation != null &&
          request.observedAt < existingAssociation.lastSeenAt) {
        return _rejected(
          AudioFileRegistrationRejectionReason.observationTooEarly,
          request,
          referenceTimestamp: existingAssociation.lastSeenAt,
        );
      }

      if (audioFile?.trackId != null && request.trackId != null &&
          audioFile!.trackId != request.trackId) {
        return AudioFileRegistrationConflict(
          reason: AudioFileRegistrationConflictReason.trackAssignmentMismatch,
          audioFileId: request.audioFileId,
        );
      }

      var createTrack = false;
      if (request.trackId != null) {
        final existingTrack = await (attachedDatabase.select(
          attachedDatabase.tracks,
        )..where((row) => row.trackId.equals(request.trackId!)))
            .getSingleOrNull();
        if (request.createTrack) {
          if (existingTrack != null) {
            return AudioFileRegistrationConflict(
              reason: AudioFileRegistrationConflictReason.trackIdCollision,
              audioFileId: request.audioFileId,
            );
          }
          createTrack = true;
        } else if (existingTrack == null) {
          return _rejected(AudioFileRegistrationRejectionReason.trackNotFound, request);
        }
      }

      final metadata =
          request.metadataSnapshot == null
              ? null
              : await (attachedDatabase.select(
                    attachedDatabase.audioFileMetadata,
                  )..where(
                    (row) => row.audioFileId.equals(request.audioFileId),
                  ))
                  .getSingleOrNull();

      if (createTrack) {
        await attachedDatabase.into(attachedDatabase.tracks).insert(
          TracksCompanion.insert(
            trackId: request.trackId!,
            createdAt: request.observedAt,
            updatedAt: request.updatedAt,
          ),
        );
      }
      final effectiveTrackId = request.trackId ?? audioFile?.trackId;

      if (audioFile == null) {
        await attachedDatabase
            .into(attachedDatabase.audioFiles)
            .insert(
              AudioFilesCompanion.insert(
                audioFileId: request.audioFileId,
                trackId: Value(effectiveTrackId),
                fileSize: Value(request.technicalSnapshot.fileSize),
                modifiedAt: Value(request.technicalSnapshot.modifiedAt),
                format: Value(request.technicalSnapshot.format),
                codec: Value(request.technicalSnapshot.codec),
                durationMs: Value(request.technicalSnapshot.durationMs),
                bitrate: Value(request.technicalSnapshot.bitrate),
                sampleRate: Value(request.technicalSnapshot.sampleRate),
                channels: Value(request.technicalSnapshot.channels),
                bitDepth: Value(request.technicalSnapshot.bitDepth),
                createdAt: request.observedAt,
                updatedAt: request.updatedAt,
              ),
            );
      } else {
        final nextUpdatedAt = audioFile.updatedAt > request.updatedAt
            ? audioFile.updatedAt
            : request.updatedAt;
        await (attachedDatabase.update(attachedDatabase.audioFiles)
              ..where(
                (row) => row.audioFileId.equals(request.audioFileId),
              ))
            .write(
              AudioFilesCompanion(
                trackId: Value(effectiveTrackId),
                fileSize: Value(request.technicalSnapshot.fileSize),
                modifiedAt: Value(request.technicalSnapshot.modifiedAt),
                format: Value(request.technicalSnapshot.format),
                codec: Value(request.technicalSnapshot.codec),
                durationMs: Value(request.technicalSnapshot.durationMs),
                bitrate: Value(request.technicalSnapshot.bitrate),
                sampleRate: Value(request.technicalSnapshot.sampleRate),
                channels: Value(request.technicalSnapshot.channels),
                bitDepth: Value(request.technicalSnapshot.bitDepth),
                updatedAt: Value(nextUpdatedAt),
              ),
            );
      }

      switch (locationAction) {
        case AudioFileRegistrationLocationAction.created:
          await attachedDatabase
              .into(attachedDatabase.audioFileLocations)
              .insert(
                AudioFileLocationsCompanion.insert(
                  locationId: resolvedLocationId,
                  audioFileId: request.audioFileId,
                  locationUri: request.locationUri,
                  normalizedUri: request.normalizedUri,
                  isCurrent: 1,
                  validFrom: request.observedAt,
                ),
              );
          break;
        case AudioFileRegistrationLocationAction.reused:
          await (attachedDatabase.update(
            attachedDatabase.audioFileLocations,
          )..where(
            (row) =>
                row.locationId.equals(resolvedLocationId) &
                row.audioFileId.equals(request.audioFileId) &
                row.isCurrent.equals(1),
          )).write(
            AudioFileLocationsCompanion(
              locationUri: Value(request.locationUri),
            ),
          );
          break;
        case AudioFileRegistrationLocationAction.moved:
          await (attachedDatabase.update(
            attachedDatabase.audioFileLocations,
          )..where(
            (row) =>
                row.locationId.equals(currentLocation!.locationId) &
                row.audioFileId.equals(request.audioFileId) &
                row.isCurrent.equals(1),
          )).write(
            AudioFileLocationsCompanion(
              isCurrent: const Value(0),
              validTo: Value(request.observedAt),
            ),
          );
          await attachedDatabase
              .into(attachedDatabase.audioFileLocations)
              .insert(
                AudioFileLocationsCompanion.insert(
                  locationId: resolvedLocationId,
                  audioFileId: request.audioFileId,
                  locationUri: request.locationUri,
                  normalizedUri: request.normalizedUri,
                  isCurrent: 1,
                  validFrom: request.observedAt,
                ),
              );
          break;
      }

      if (existingAssociation == null) {
        await attachedDatabase
            .into(attachedDatabase.sourceAudioFiles)
            .insert(
              SourceAudioFilesCompanion.insert(
                sourceId: request.sourceId,
                audioFileId: request.audioFileId,
                locationId: resolvedLocationId,
                relativePath: Value(request.relativePath),
                firstSeenAt: request.observedAt,
                lastSeenAt: request.observedAt,
                lastScanId: Value(
                  request.processingCompleted ? request.scanId : null,
                ),
                presenceStatus: 'present',
              ),
            );
      } else {
        await (attachedDatabase.update(
          attachedDatabase.sourceAudioFiles,
        )..where(
          (row) =>
              row.sourceId.equals(request.sourceId) &
              row.locationId.equals(resolvedLocationId),
        )).write(
          SourceAudioFilesCompanion(
            relativePath: Value(request.relativePath),
            lastSeenAt: Value(request.observedAt),
            lastScanId: Value(
              request.processingCompleted ? request.scanId : null,
            ),
            presenceStatus: const Value('present'),
          ),
        );
      }

      var metadataAction =
          AudioFileRegistrationMetadataAction.notProvided;
      final metadataSnapshot = request.metadataSnapshot;
      if (metadataSnapshot != null) {
        if (metadata == null) {
          await attachedDatabase
              .into(attachedDatabase.audioFileMetadata)
              .insert(
                AudioFileMetadataCompanion.insert(
                  audioFileId: request.audioFileId,
                  title: Value(metadataSnapshot.title),
                  artist: Value(metadataSnapshot.artist),
                  album: Value(metadataSnapshot.album),
                  trackNumber: Value(metadataSnapshot.trackNumber),
                  trackTotal: Value(metadataSnapshot.trackTotal),
                  year: Value(metadataSnapshot.year),
                  extraMetadataJson: Value(
                    metadataSnapshot.extraMetadataJson,
                  ),
                  readAt: metadataSnapshot.readAt,
                ),
              );
          metadataAction = AudioFileRegistrationMetadataAction.inserted;
        } else {
          await (attachedDatabase.update(
            attachedDatabase.audioFileMetadata,
          )..where(
            (row) => row.audioFileId.equals(request.audioFileId),
          )).write(
            AudioFileMetadataCompanion(
              title: Value(metadataSnapshot.title),
              artist: Value(metadataSnapshot.artist),
              album: Value(metadataSnapshot.album),
              trackNumber: Value(metadataSnapshot.trackNumber),
              trackTotal: Value(metadataSnapshot.trackTotal),
              year: Value(metadataSnapshot.year),
              extraMetadataJson: Value(
                metadataSnapshot.extraMetadataJson,
              ),
              readAt: Value(metadataSnapshot.readAt),
            ),
          );
          metadataAction = AudioFileRegistrationMetadataAction.updated;
        }
      }

      if (request.trackId != null && request.processingCompleted &&
          metadataSnapshot != null) {
        await _applyEmbeddedTrackMetadata(
          trackId: request.trackId!,
          sourceAudioFileId: request.audioFileId,
          updatedAt: request.updatedAt,
          title: metadataSnapshot.title,
          year: metadataSnapshot.year,
        );
      }

      return AudioFileRegistrationSuccess(
        audioFileId: request.audioFileId,
        locationId: resolvedLocationId,
        audioFileCreated: audioFile == null,
        locationAction: locationAction,
        associationCreated: existingAssociation == null,
        metadataAction: metadataAction,
        checkpoint: request.processingCompleted
            ? AudioFileRegistrationCheckpoint.recorded
            : AudioFileRegistrationCheckpoint.cleared,
      );
    });
  }

  Future<void> _applyEmbeddedTrackMetadata({
    required String trackId,
    required String sourceAudioFileId,
    required int updatedAt,
    required String? title,
    required int? year,
  }) async {
    final current = await (attachedDatabase.select(
      attachedDatabase.trackMetadata,
    )..where((row) => row.trackId.equals(trackId))).getSingleOrNull();
    if (current == null && title == null && year == null) return;

    final titleIsUserManaged = current?.titleOrigin == 'user';
    final yearIsUserManaged = current?.yearOrigin == 'user';
    await attachedDatabase.into(attachedDatabase.trackMetadata).insertOnConflictUpdate(
      TrackMetadataCompanion.insert(
        trackId: trackId,
        title: Value(titleIsUserManaged ? current!.title : title),
        titleOrigin: Value(titleIsUserManaged ? 'user' : (title == null ? null : 'embedded')),
        titleSourceAudioFileId: Value(titleIsUserManaged ? current!.titleSourceAudioFileId : (title == null ? null : sourceAudioFileId)),
        year: Value(yearIsUserManaged ? current!.year : year),
        yearOrigin: Value(yearIsUserManaged ? 'user' : (year == null ? null : 'embedded')),
        yearSourceAudioFileId: Value(yearIsUserManaged ? current!.yearSourceAudioFileId : (year == null ? null : sourceAudioFileId)),
        genre: Value(current?.genre),
        genreOrigin: Value(current?.genreOrigin),
        genreSourceAudioFileId: Value(current?.genreSourceAudioFileId),
        comment: Value(current?.comment),
        commentOrigin: Value(current?.commentOrigin),
        commentSourceAudioFileId: Value(current?.commentSourceAudioFileId),
        artworkAssetId: Value(current?.artworkAssetId),
        artworkOrigin: Value(current?.artworkOrigin),
        artworkSourceAudioFileId: Value(current?.artworkSourceAudioFileId),
        updatedAt: updatedAt,
      ),
    );
  }

  AudioFileRegistrationResult? _validateRequest(
    AudioFileRegistrationRequest request,
  ) {
    if (request.audioFileId.trim().isEmpty ||
        request.sourceId.trim().isEmpty ||
        request.scanId.trim().isEmpty ||
        request.locationUri.trim().isEmpty ||
        request.normalizedUri.trim().isEmpty ||
        (request.trackId != null && request.trackId!.trim().isEmpty) ||
        (request.createTrack && request.trackId == null) ||
        (request.trackId != null && !request.processingCompleted) ||
        (request.expectedCurrentLocationId != null &&
            request.expectedCurrentLocationId!.trim().isEmpty) ||
        request.observedAt < 0 ||
        request.updatedAt < 0) {
      return _rejected(
        AudioFileRegistrationRejectionReason.invalidRequest,
        request,
      );
    }

    final technical = request.technicalSnapshot;
    if ((technical.fileSize != null && technical.fileSize! < 0) ||
        (technical.durationMs != null && technical.durationMs! < 0) ||
        (technical.bitrate != null && technical.bitrate! <= 0) ||
        (technical.sampleRate != null && technical.sampleRate! <= 0) ||
        (technical.channels != null && technical.channels! <= 0) ||
        (technical.bitDepth != null && technical.bitDepth! <= 0)) {
      return _rejected(
        AudioFileRegistrationRejectionReason.invalidTechnicalSnapshot,
        request,
      );
    }

    final metadata = request.metadataSnapshot;
    if (metadata != null &&
        (metadata.readAt < 0 ||
            (metadata.trackNumber != null && metadata.trackNumber! <= 0) ||
            (metadata.trackTotal != null && metadata.trackTotal! <= 0) ||
            (metadata.year != null && metadata.year! <= 0))) {
      return _rejected(
        AudioFileRegistrationRejectionReason.invalidMetadataSnapshot,
        request,
      );
    }

    return null;
  }

  AudioFileRegistrationRejected _rejected(
    AudioFileRegistrationRejectionReason reason,
    AudioFileRegistrationRequest request, {
    int? referenceTimestamp,
  }) {
    return AudioFileRegistrationRejected(
      reason: reason,
      sourceId: request.sourceId,
      scanId: request.scanId,
      observedAt: request.observedAt,
      referenceTimestamp: referenceTimestamp,
    );
  }
}
