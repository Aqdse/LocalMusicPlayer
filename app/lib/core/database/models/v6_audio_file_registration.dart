/// Complete technical properties observed for one physical v6 AudioFile.
class V6AudioFileTechnicalSnapshot {
  const V6AudioFileTechnicalSnapshot({
    required this.fileSize,
    required this.modifiedAt,
    required this.format,
    required this.codec,
    required this.durationMs,
    required this.bitrate,
    required this.sampleRate,
    required this.totalSamples,
    required this.channels,
    required this.bitDepth,
  });

  final int? fileSize;
  final int? modifiedAt;
  final String? format;
  final String? codec;
  final int? durationMs;
  final int? bitrate;
  final int? sampleRate;
  final int? totalSamples;
  final int? channels;
  final int? bitDepth;
}

/// Embedded metadata belonging to a physical AudioFile, not a logical Track.
class V6AudioFileMetadataSnapshot {
  const V6AudioFileMetadataSnapshot({
    required this.title,
    required this.artist,
    required this.album,
    required this.trackNumber,
    required this.trackTotal,
    required this.year,
    required this.extraMetadataJson,
    required this.readAt,
  });

  final String? title;
  final String? artist;
  final String? album;
  final int? trackNumber;
  final int? trackTotal;
  final int? year;
  final String? extraMetadataJson;
  final int readAt;
}

/// Physical AudioFile registration input with an optional atomic Track/Segment assignment.
class V6AudioFileRegistrationRequest {
  const V6AudioFileRegistrationRequest({
    required this.audioFileId,
    required this.sourceId,
    required this.scanId,
    required this.locationUri,
    required this.normalizedUri,
    required this.expectedCurrentLocationId,
    required this.newLocationId,
    required this.relativePath,
    required this.observedAt,
    required this.updatedAt,
    required this.technical,
    required this.processingCompleted,
    this.metadata,
    this.trackAssignment,
  });

  final String audioFileId;
  final String sourceId;
  final String scanId;
  final String locationUri;
  final String normalizedUri;
  final String? expectedCurrentLocationId;
  final String? newLocationId;
  final String? relativePath;
  final int observedAt;
  final int updatedAt;
  final V6AudioFileTechnicalSnapshot technical;
  final V6AudioFileMetadataSnapshot? metadata;
  final V6TrackSegmentAssignment? trackAssignment;
  final bool processingCompleted;
}

class V6TrackSegmentAssignment {
  const V6TrackSegmentAssignment({required this.trackId, required this.segmentId, required this.createTrack});
  final String trackId;
  final String segmentId;
  final bool createTrack;
}

enum V6AudioFileLocationAction { created, reused, moved }
enum V6AudioFileMetadataAction { notProvided, inserted, updated }

enum V6AudioFileRegistrationRejectionReason {
  invalidRequest,
  invalidTechnicalSnapshot,
  invalidMetadataSnapshot,
  sourceNotFound,
  sourceDeleted,
  sourceUnavailable,
  trackNotFound,
  scanNotFound,
  scanNotRunning,
  scanSourceMismatch,
  observationTooEarly,
}

enum V6AudioFileRegistrationConflictReason {
  currentLocationChanged,
  normalizedUriOwnedByAnotherAudioFile,
  audioFileIdCollision,
  locationIdCollision,
  sourceAssociationMismatch,
  trackIdCollision,
  segmentIdCollision,
  wholeFileSegmentAssignedElsewhere,
}

sealed class V6AudioFileRegistrationResult {
  const V6AudioFileRegistrationResult();
}

class V6AudioFileRegistrationSuccess extends V6AudioFileRegistrationResult {
  const V6AudioFileRegistrationSuccess({
    required this.audioFileId,
    required this.locationId,
    required this.audioFileCreated,
    required this.locationAction,
    required this.associationCreated,
    required this.metadataAction,
    required this.checkpointRecorded,
    this.trackId,
    this.segmentId,
    this.segmentCreated = false,
  });

  final String audioFileId;
  final String locationId;
  final bool audioFileCreated;
  final V6AudioFileLocationAction locationAction;
  final bool associationCreated;
  final V6AudioFileMetadataAction metadataAction;
  final bool checkpointRecorded;
  final String? trackId;
  final String? segmentId;
  final bool segmentCreated;
}

class V6AudioFileRegistrationRejected extends V6AudioFileRegistrationResult {
  const V6AudioFileRegistrationRejected(this.reason);
  final V6AudioFileRegistrationRejectionReason reason;
}

class V6AudioFileRegistrationConflict extends V6AudioFileRegistrationResult {
  const V6AudioFileRegistrationConflict(
    this.reason, {
    this.ownerAudioFileId,
    this.actualLocationId,
  });
  final V6AudioFileRegistrationConflictReason reason;
  final String? ownerAudioFileId;
  final String? actualLocationId;
}

class V6AudioFileRegistrationFailure extends V6AudioFileRegistrationResult {
  const V6AudioFileRegistrationFailure();
}
