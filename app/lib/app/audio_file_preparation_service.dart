import '../features/media_library/core/audio_file_inspector.dart';
import '../features/media_library/core/audio_metadata_reader.dart';
import '../features/media_library/domain/audio_track_metadata.dart';

/// Identifies one request to prepare a selected audio file.
class AudioFilePreparationOperation {
  final int id;

  const AudioFilePreparationOperation._(this.id);
}

class PreparedAudioFile {
  final int operationId;
  final AudioTrackMetadata metadata;
  final Duration? duration;

  const PreparedAudioFile({
    required this.operationId,
    required this.metadata,
    required this.duration,
  });
}

/// App-level coordinator for preparing file information for consumers.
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

  /// Starts a new preparation request and invalidates every earlier request.
  AudioFilePreparationOperation beginOperation() {
    return AudioFilePreparationOperation._(++_latestOperationId);
  }

  /// Whether [result] belongs to the newest preparation request.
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
      // A technical-inspection failure must not make the file unplayable.
      // Embedded metadata remains a fallback for duration and display data.
    }

    final metadata = await _metadataReader.readMetadata(path);
    final duration = inspection?.duration ??
        (metadata.durationMs == null
            ? null
            : Duration(milliseconds: metadata.durationMs!));

    return PreparedAudioFile(
      operationId: operation.id,
      metadata: metadata.withDuration(duration),
      duration: duration,
    );
  }
}
