/// Stable outcomes returned by atomic Audio File registration.
///
/// These types are deliberately independent of Drift and SQLite so callers
/// can handle persistence outcomes without depending on database internals.
sealed class AudioFileRegistrationResult {
  const AudioFileRegistrationResult();
}

final class AudioFileRegistrationSuccess
    extends AudioFileRegistrationResult {
  const AudioFileRegistrationSuccess({
    required this.audioFileId,
    required this.locationId,
    required this.audioFileCreated,
    required this.locationAction,
    required this.associationCreated,
    required this.metadataAction,
    required this.checkpoint,
  });

  final String audioFileId;
  final String locationId;
  final bool audioFileCreated;
  final AudioFileRegistrationLocationAction locationAction;
  final bool associationCreated;
  final AudioFileRegistrationMetadataAction metadataAction;
  final AudioFileRegistrationCheckpoint checkpoint;
}

enum AudioFileRegistrationLocationAction { created, reused, moved }

enum AudioFileRegistrationMetadataAction { notProvided, inserted, updated }

enum AudioFileRegistrationCheckpoint { recorded, cleared }

final class AudioFileRegistrationRejected
    extends AudioFileRegistrationResult {
  const AudioFileRegistrationRejected({
    required this.reason,
    this.sourceId,
    this.scanId,
    this.observedAt,
    this.referenceTimestamp,
  });

  final AudioFileRegistrationRejectionReason reason;
  final String? sourceId;
  final String? scanId;
  final int? observedAt;

  /// Timestamp that made the observation invalid, when applicable.
  final int? referenceTimestamp;
}

enum AudioFileRegistrationRejectionReason {
  sourceNotFound,
  sourceDeleted,
  sourceUnavailable,
  scanNotFound,
  scanNotRunning,
  scanSourceMismatch,
  invalidRequest,
  invalidTechnicalSnapshot,
  invalidMetadataSnapshot,
  observationTooEarly,
  trackNotFound,
}

final class AudioFileRegistrationConflict
    extends AudioFileRegistrationResult {
  const AudioFileRegistrationConflict({
    required this.reason,
    this.audioFileId,
    this.expectedCurrentLocationId,
    this.actualCurrentLocationId,
    this.ownerAudioFileId,
  });

  final AudioFileRegistrationConflictReason reason;
  final String? audioFileId;
  final String? expectedCurrentLocationId;
  final String? actualCurrentLocationId;
  final String? ownerAudioFileId;
}

enum AudioFileRegistrationConflictReason {
  currentLocationChanged,
  normalizedUriOwnedByAnotherAudioFile,
  audioFileIdCollision,
  locationIdCollision,
  sourceAssociationMismatch,
  trackIdCollision,
  trackAssignmentMismatch,
}

final class AudioFileRegistrationFailure
    extends AudioFileRegistrationResult {
  const AudioFileRegistrationFailure({
    required this.reason,
    this.correlationId,
  });

  final AudioFileRegistrationFailureReason reason;
  final String? correlationId;
}

enum AudioFileRegistrationFailureReason {
  unexpectedPersistenceFailure,
}
