import 'audio_file_properties.dart';
import 'audio_track_metadata.dart';

/// Describes the outcome of processing one discovered audio resource.
///
/// A completed result means the processing pipeline ran without an error.
/// Individual metadata values may still be null because tags are optional.
enum AudioFileProcessingStatus { completed, failed, unsupported }

/// A stable, platform-independent reason why processing did not complete.
enum AudioFileProcessingFailure {
  resourceUnavailable,
  inspectionFailed,
  metadataReadFailed,
  unknown,
}

/// Result returned by the `AudioFileProcessor` contract.
///
/// A failed result may retain technical properties or descriptive metadata
/// that were read successfully before a later processing step failed. The
/// caller must not treat a failed result as a completed processing checkpoint.
final class AudioFileProcessingResult {
  const AudioFileProcessingResult.completed({
    required AudioFileProperties technicalProperties,
    required AudioTrackMetadata metadata,
  }) : status = AudioFileProcessingStatus.completed,
       technicalProperties = technicalProperties,
       metadata = metadata,
       failure = null,
       diagnosticDetails = null;

  const AudioFileProcessingResult.failed({
    required AudioFileProcessingFailure failure,
    this.technicalProperties,
    this.metadata,
    this.diagnosticDetails,
  }) : status = AudioFileProcessingStatus.failed,
       failure = failure;

  const AudioFileProcessingResult.unsupported()
    : status = AudioFileProcessingStatus.unsupported,
      technicalProperties = null,
      metadata = null,
      failure = null,
      diagnosticDetails = null;

  final AudioFileProcessingStatus status;

  /// Technical properties, when the inspection stage completed.
  final AudioFileProperties? technicalProperties;

  /// Embedded metadata, when the metadata-reading stage completed.
  ///
  /// A non-null object with all-null fields is a valid result: the file may
  /// simply contain no descriptive tags.
  final AudioTrackMetadata? metadata;

  /// Non-null only when [status] is [AudioFileProcessingStatus.failed].
  final AudioFileProcessingFailure? failure;

  /// Raw platform parser details retained only for diagnostic reports.
  final String? diagnosticDetails;

  bool get isCompleted => status == AudioFileProcessingStatus.completed;

  bool get hasFailed => status == AudioFileProcessingStatus.failed;

  bool get isUnsupported => status == AudioFileProcessingStatus.unsupported;
}
