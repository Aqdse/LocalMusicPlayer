import '../domain/audio_track_metadata.dart';

/// Public contract for reading embedded audio-file metadata.
///
/// Consumers depend on this contract, not on a concrete metadata parser.
abstract interface class AudioMetadataReader {
  Future<AudioTrackMetadata> readMetadata(String path);
}
