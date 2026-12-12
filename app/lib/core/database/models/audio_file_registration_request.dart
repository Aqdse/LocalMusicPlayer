import 'audio_file_metadata_snapshot.dart';
import 'audio_file_technical_snapshot.dart';

/// Complete persistence input for one file observed by a running Source scan.
///
/// Audio File identity is decided by Media Library before this request reaches
/// Local Database. This request intentionally contains no Track ID or
/// fingerprint fields; existing values are preserved by registration.
class AudioFileRegistrationRequest {
  const AudioFileRegistrationRequest({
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
    required this.technicalSnapshot,
    required this.metadataSnapshot,
    required this.processingCompleted,
    this.trackId,
    this.createTrack = false,
  });

  final String audioFileId;
  final String sourceId;
  final String scanId;

  /// Current locator supplied by Storage.
  final String locationUri;

  /// Storage-normalized locator used for identity and uniqueness checks.
  final String normalizedUri;

  /// Current Location ID observed before file processing; null means none.
  final String? expectedCurrentLocationId;

  /// ID to use only when registration must create a new Location.
  final String? newLocationId;

  final String? relativePath;

  /// UTC Unix milliseconds when the physical resource was observed.
  final int observedAt;

  /// UTC Unix milliseconds for the Audio File row update timestamp.
  final int updatedAt;

  final AudioFileTechnicalSnapshot technicalSnapshot;
  final AudioFileMetadataSnapshot? metadataSnapshot;

  /// False records the observation but clears the durable resume checkpoint.
  final bool processingCompleted;

  /// Track identity selected by Media Library's Identity Resolver.
  /// Null preserves an existing assignment and leaves a new Audio File unassigned.
  final String? trackId;

  /// Whether this transaction must create [trackId] before assigning the file.
  final bool createTrack;
}
