
import '../features/media_library/core/audio_file_inspector.dart';
import '../features/media_library/core/audio_metadata_reader.dart';
import '../features/media_library/domain/audio_file_properties.dart';
import '../features/media_library/domain/audio_track_metadata.dart';

/// Identifies one request to prepare a selected audio file.
class AudioFilePreparationOperation {
  final int id;

  const AudioFilePreparationOperation._(this.id);
}

/// Contains descriptive metadata and technical properties of one audio file.
class PreparedAudioFile {
  final int operationId;

  /// Descriptive metadata embedded in the audio file.
  final AudioTrackMetadata metadata;

  /// Technical properties of this particular physical audio file.
  final AudioFileProperties fileProperties;

  const PreparedAudioFile({
    required this.operationId,
    required this.metadata,
    required this.fileProperties,
  });

  /// Compatibility accessor used by Playback Core.
  Duration? get duration => fileProperties.duration;
}

/// App-level coordinator for preparing file information for consumers.
///
/// It depends only on Media Library contracts and contains no parsing logic.
class AudioFilePreparationService {
  final AudioFileInspector _inspector;
  final AudioMetadataReader _metadataReader;

  int _latestOperationId = 0;

  AudioFilePreparationService({
    required AudioFileInspector inspector,
    required AudioMetadataReader metadataReader,
  }) : _inspector = inspector,
       _metadataReader = metadataReader;

  AudioFilePreparationOperation beginOperation() {
    return AudioFilePreparationOperation._(++_latestOperationId);
  }

  bool isCurrent(PreparedAudioFile result) {
    return result.operationId == _latestOperationId;
  }

  Future<PreparedAudioFile> prepare(
    String path, {
    required AudioFilePreparationOperation operation,
  }) async {
    AudioFileInspection? inspection;

    try {
      inspection = await _inspector.inspect(path);
    } catch (_) {
      // Inspection failure does not make an otherwise playable file unusable.
      // Unknown technical properties remain null.
    }

    final metadata = await _metadataReader.readMetadata(path);

    final fileProperties =
        inspection?.properties ?? const AudioFileProperties();

    return PreparedAudioFile(
      operationId: operation.id,
      metadata: metadata,
      fileProperties: fileProperties,
    );
  }
}
