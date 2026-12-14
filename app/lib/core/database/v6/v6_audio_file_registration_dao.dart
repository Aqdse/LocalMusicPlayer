import 'package:drift/drift.dart';

import '../models/v6_audio_file_registration.dart';
import '../schema_v6_database.dart';

/// All writes for one v6 physical-file observation occur in one transaction.
class V6AudioFileRegistrationDao extends DatabaseAccessor<SchemaV6Database> {
  V6AudioFileRegistrationDao(super.attachedDatabase);

  Future<V6AudioFileRegistrationResult> registerFile(
    V6AudioFileRegistrationRequest request,
  ) async {
    final invalid = _validate(request);
    if (invalid != null) return invalid;

    try {
      return await attachedDatabase.transaction(() async {
        final source = await (select(attachedDatabase.musicSources)
              ..where((r) => r.sourceId.equals(request.sourceId)))
            .getSingleOrNull();
        if (source == null) {
          return const V6AudioFileRegistrationRejected(
            V6AudioFileRegistrationRejectionReason.sourceNotFound,
          );
        }
        if (source.deletedAt != null) {
          return const V6AudioFileRegistrationRejected(
            V6AudioFileRegistrationRejectionReason.sourceDeleted,
          );
        }
        if (source.accessStatus != 'available') {
          return const V6AudioFileRegistrationRejected(
            V6AudioFileRegistrationRejectionReason.sourceUnavailable,
          );
        }

        final scan = await (select(attachedDatabase.sourceScanRuns)
              ..where((r) => r.scanId.equals(request.scanId)))
            .getSingleOrNull();
        if (scan == null) {
          return const V6AudioFileRegistrationRejected(
            V6AudioFileRegistrationRejectionReason.scanNotFound,
          );
        }
        if (scan.sourceId != request.sourceId) {
          return const V6AudioFileRegistrationRejected(
            V6AudioFileRegistrationRejectionReason.scanSourceMismatch,
          );
        }
        if (scan.status != 'running') {
          return const V6AudioFileRegistrationRejected(
            V6AudioFileRegistrationRejectionReason.scanNotRunning,
          );
        }

        final audio = await (select(attachedDatabase.audioFiles)
              ..where((r) => r.audioFileId.equals(request.audioFileId)))
            .getSingleOrNull();
        final current = audio == null
            ? null
            : await (select(attachedDatabase.audioFileLocations)
                  ..where((r) =>
                      r.audioFileId.equals(request.audioFileId) &
                      r.isCurrent.equals(1)))
                .getSingleOrNull();

        // An existing AudioFile without a current Location is an orphaned
        // identity, not a record that this observation may silently adopt.
        if (audio != null && current == null) {
          return const V6AudioFileRegistrationConflict(
            V6AudioFileRegistrationConflictReason.audioFileIdCollision,
          );
        }

        final assignment = request.trackAssignment;
        TrackAudioFileSegment? existingWholeSegment;
        if (assignment != null) {
          if (assignment.trackId.trim().isEmpty ||
              assignment.segmentId.trim().isEmpty) {
            return const V6AudioFileRegistrationRejected(
              V6AudioFileRegistrationRejectionReason.invalidRequest,
            );
          }
          // Resolve the existing segment before interpreting createTrack.
          // A retry must reuse the persisted Track/Segment even if the caller
          // still carries the original createTrack=true decision.
          existingWholeSegment = await (select(
            attachedDatabase.trackAudioFileSegments,
          )..where((r) =>
              r.audioFileId.equals(request.audioFileId) &
              r.isActive.equals(1) &
              r.cueSheetTrackId.isNull())).getSingleOrNull();
          if (existingWholeSegment != null &&
              existingWholeSegment.trackId != assignment.trackId) {
            return const V6AudioFileRegistrationConflict(
              V6AudioFileRegistrationConflictReason.wholeFileSegmentAssignedElsewhere,
            );
          }

          final track = await (select(attachedDatabase.tracks)
                ..where((r) => r.trackId.equals(assignment.trackId)))
              .getSingleOrNull();
          if (existingWholeSegment == null) {
            if (assignment.createTrack && track != null) {
              return const V6AudioFileRegistrationConflict(
                V6AudioFileRegistrationConflictReason.trackIdCollision,
              );
            }
            if (!assignment.createTrack && track == null) {
              return const V6AudioFileRegistrationRejected(
                V6AudioFileRegistrationRejectionReason.trackNotFound,
              );
            }
            final occupiedSegment = await (select(
              attachedDatabase.trackAudioFileSegments,
            )..where((r) => r.segmentId.equals(assignment.segmentId)))
                .getSingleOrNull();
            if (occupiedSegment != null) {
              return const V6AudioFileRegistrationConflict(
                V6AudioFileRegistrationConflictReason.segmentIdCollision,
              );
            }
          }
        }

        if (current?.locationId != request.expectedCurrentLocationId) {
          return V6AudioFileRegistrationConflict(
            V6AudioFileRegistrationConflictReason.currentLocationChanged,
            actualLocationId: current?.locationId,
          );
        }
        if (current != null && request.observedAt < current.validFrom) {
          return const V6AudioFileRegistrationRejected(
            V6AudioFileRegistrationRejectionReason.observationTooEarly,
          );
        }

        final owner = await (select(attachedDatabase.audioFileLocations)
              ..where((r) =>
                  r.normalizedUri.equals(request.normalizedUri) &
                  r.isCurrent.equals(1)))
            .getSingleOrNull();
        if (owner != null && owner.audioFileId != request.audioFileId) {
          return V6AudioFileRegistrationConflict(
            V6AudioFileRegistrationConflictReason
                .normalizedUriOwnedByAnotherAudioFile,
            ownerAudioFileId: owner.audioFileId,
          );
        }

        final action = current == null
            ? V6AudioFileLocationAction.created
            : current.normalizedUri == request.normalizedUri
                ? V6AudioFileLocationAction.reused
                : V6AudioFileLocationAction.moved;
        if (action != V6AudioFileLocationAction.reused &&
            (request.newLocationId == null ||
                request.newLocationId!.trim().isEmpty)) {
          return const V6AudioFileRegistrationRejected(
            V6AudioFileRegistrationRejectionReason.invalidRequest,
          );
        }
        final locationId = action == V6AudioFileLocationAction.reused
            ? current!.locationId
            : request.newLocationId!;

        if (action != V6AudioFileLocationAction.reused) {
          final occupied = await (select(attachedDatabase.audioFileLocations)
                ..where((r) => r.locationId.equals(locationId)))
              .getSingleOrNull();
          if (occupied != null) {
            return const V6AudioFileRegistrationConflict(
              V6AudioFileRegistrationConflictReason.locationIdCollision,
            );
          }
        }

        final association = await (select(attachedDatabase.sourceAudioFiles)
              ..where((r) =>
                  r.sourceId.equals(request.sourceId) &
                  r.locationId.equals(locationId)))
            .getSingleOrNull();
        if (association != null &&
            association.audioFileId != request.audioFileId) {
          return const V6AudioFileRegistrationConflict(
            V6AudioFileRegistrationConflictReason.sourceAssociationMismatch,
          );
        }
        if (association != null &&
            request.observedAt < association.lastSeenAt) {
          return const V6AudioFileRegistrationRejected(
            V6AudioFileRegistrationRejectionReason.observationTooEarly,
          );
        }

        final metadata = request.metadata == null
            ? null
            : await (select(attachedDatabase.audioFileMetadata)
                  ..where((r) => r.audioFileId.equals(request.audioFileId)))
                .getSingleOrNull();

        final t = request.technical;
        if (audio == null) {
          await into(attachedDatabase.audioFiles).insert(
            AudioFilesCompanion.insert(
              audioFileId: request.audioFileId,
              fileSize: Value(t.fileSize),
              modifiedAt: Value(t.modifiedAt),
              format: Value(t.format),
              codec: Value(t.codec),
              durationMs: Value(t.durationMs),
              bitrate: Value(t.bitrate),
              sampleRate: Value(t.sampleRate),
              totalSamples: Value(t.totalSamples),
              channels: Value(t.channels),
              bitDepth: Value(t.bitDepth),
              createdAt: request.observedAt,
              updatedAt: request.updatedAt,
            ),
          );
        } else {
          await (update(attachedDatabase.audioFiles)
                ..where((r) => r.audioFileId.equals(request.audioFileId)))
              .write(AudioFilesCompanion(
            fileSize: Value(t.fileSize),
            modifiedAt: Value(t.modifiedAt),
            format: Value(t.format),
            codec: Value(t.codec),
            durationMs: Value(t.durationMs),
            bitrate: Value(t.bitrate),
            sampleRate: Value(t.sampleRate),
            totalSamples: Value(t.totalSamples),
            channels: Value(t.channels),
            bitDepth: Value(t.bitDepth),
            updatedAt: Value(audio.updatedAt > request.updatedAt
                ? audio.updatedAt
                : request.updatedAt),
          ));
        }

        if (action == V6AudioFileLocationAction.created) {
          await into(attachedDatabase.audioFileLocations).insert(
            AudioFileLocationsCompanion.insert(
              locationId: locationId,
              audioFileId: request.audioFileId,
              locationUri: request.locationUri,
              normalizedUri: request.normalizedUri,
              isCurrent: 1,
              validFrom: request.observedAt,
            ),
          );
        } else if (action == V6AudioFileLocationAction.reused) {
          await (update(attachedDatabase.audioFileLocations)
                ..where((r) => r.locationId.equals(locationId)))
              .write(AudioFileLocationsCompanion(
            locationUri: Value(request.locationUri),
          ));
        } else {
          await (update(attachedDatabase.audioFileLocations)
                ..where((r) => r.locationId.equals(current!.locationId)))
              .write(AudioFileLocationsCompanion(
            isCurrent: const Value(0),
            validTo: Value(request.observedAt),
          ));
          await into(attachedDatabase.audioFileLocations).insert(
            AudioFileLocationsCompanion.insert(
              locationId: locationId,
              audioFileId: request.audioFileId,
              locationUri: request.locationUri,
              normalizedUri: request.normalizedUri,
              isCurrent: 1,
              validFrom: request.observedAt,
            ),
          );
        }

        if (association == null) {
          await into(attachedDatabase.sourceAudioFiles).insert(
            SourceAudioFilesCompanion.insert(
              sourceId: request.sourceId,
              audioFileId: request.audioFileId,
              locationId: locationId,
              relativePath: Value(request.relativePath),
              firstSeenAt: request.observedAt,
              lastSeenAt: request.observedAt,
              lastScanId: Value(request.processingCompleted ? request.scanId : null),
              presenceStatus: 'present',
            ),
          );
        } else {
          await (update(attachedDatabase.sourceAudioFiles)
                ..where((r) =>
                    r.sourceId.equals(request.sourceId) &
                    r.locationId.equals(locationId)))
              .write(SourceAudioFilesCompanion(
            relativePath: Value(request.relativePath),
            lastSeenAt: Value(request.observedAt),
            lastScanId: Value(request.processingCompleted ? request.scanId : null),
            presenceStatus: const Value('present'),
          ));
        }

        var metadataAction = V6AudioFileMetadataAction.notProvided;
        final m = request.metadata;
        if (m != null) {
          if (metadata == null) {
            await into(attachedDatabase.audioFileMetadata).insert(
              AudioFileMetadataCompanion.insert(
                audioFileId: request.audioFileId,
                title: Value(m.title),
                artist: Value(m.artist),
                album: Value(m.album),
                trackNumber: Value(m.trackNumber),
                trackTotal: Value(m.trackTotal),
                year: Value(m.year),
                extraMetadataJson: Value(m.extraMetadataJson),
                readAt: m.readAt,
              ),
            );
            metadataAction = V6AudioFileMetadataAction.inserted;
          } else {
            await (update(attachedDatabase.audioFileMetadata)
                  ..where((r) => r.audioFileId.equals(request.audioFileId)))
                .write(AudioFileMetadataCompanion(
              title: Value(m.title),
              artist: Value(m.artist),
              album: Value(m.album),
              trackNumber: Value(m.trackNumber),
              trackTotal: Value(m.trackTotal),
              year: Value(m.year),
              extraMetadataJson: Value(m.extraMetadataJson),
              readAt: Value(m.readAt),
            ));
            metadataAction = V6AudioFileMetadataAction.updated;
          }
        }

        var registeredTrackId = existingWholeSegment?.trackId;
        var registeredSegmentId = existingWholeSegment?.segmentId;
        var segmentCreated = false;
        if (assignment != null && existingWholeSegment == null) {
          if (assignment.createTrack) {
            await into(attachedDatabase.tracks).insert(
              TracksCompanion.insert(
                trackId: assignment.trackId,
                createdAt: request.observedAt,
                updatedAt: request.updatedAt,
              ),
            );
          }
          await into(attachedDatabase.trackAudioFileSegments).insert(
            TrackAudioFileSegmentsCompanion.insert(
              segmentId: assignment.segmentId,
              trackId: assignment.trackId,
              audioFileId: request.audioFileId,
              createdAt: request.observedAt,
            ),
          );
          registeredTrackId = assignment.trackId;
          registeredSegmentId = assignment.segmentId;
          segmentCreated = true;
        }

        if (!request.processingCompleted) {
          await (update(attachedDatabase.sourceScanRuns)
                ..where((r) => r.scanId.equals(request.scanId)))
              .write(SourceScanRunsCompanion(
            errorCount: Value(scan.errorCount + 1),
            updatedAt: Value(request.updatedAt),
          ));
        }

        return V6AudioFileRegistrationSuccess(
          audioFileId: request.audioFileId,
          locationId: locationId,
          audioFileCreated: audio == null,
          locationAction: action,
          associationCreated: association == null,
          metadataAction: metadataAction,
          checkpointRecorded: request.processingCompleted,
          trackId: registeredTrackId,
          segmentId: registeredSegmentId,
          segmentCreated: segmentCreated,
        );
      });
    } on Exception {
      return const V6AudioFileRegistrationFailure();
    }
  }

  V6AudioFileRegistrationResult? _validate(
    V6AudioFileRegistrationRequest r,
  ) {
    if (r.audioFileId.trim().isEmpty ||
        r.sourceId.trim().isEmpty ||
        r.scanId.trim().isEmpty ||
        r.locationUri.trim().isEmpty ||
        r.normalizedUri.trim().isEmpty ||
        (r.expectedCurrentLocationId?.trim().isEmpty ?? false) ||
        r.observedAt < 0 ||
        r.updatedAt < 0 ||
        (r.newLocationId?.trim().isEmpty ?? false)) {
      return const V6AudioFileRegistrationRejected(
        V6AudioFileRegistrationRejectionReason.invalidRequest,
      );
    }
    final t = r.technical;
    if ((t.fileSize != null && t.fileSize! < 0) ||
        (t.durationMs != null && t.durationMs! < 0) ||
        (t.totalSamples != null && t.totalSamples! < 0) ||
        (t.bitrate != null && t.bitrate! <= 0) ||
        (t.sampleRate != null && t.sampleRate! <= 0) ||
        (t.channels != null && t.channels! <= 0) ||
        (t.bitDepth != null && t.bitDepth! <= 0)) {
      return const V6AudioFileRegistrationRejected(
        V6AudioFileRegistrationRejectionReason.invalidTechnicalSnapshot,
      );
    }
    final m = r.metadata;
    if (m != null &&
        (m.readAt < 0 ||
            (m.trackNumber != null && m.trackNumber! <= 0) ||
            (m.trackTotal != null && m.trackTotal! <= 0) ||
            (m.year != null && m.year! <= 0))) {
      return const V6AudioFileRegistrationRejected(
        V6AudioFileRegistrationRejectionReason.invalidMetadataSnapshot,
      );
    }
    return null;
  }
}
