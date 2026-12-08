import '../../../core/storage/storage_file_entry.dart';
import '../domain/audio_file_processing_result.dart';

/// Processes one audio file discovered by the platform-independent Storage
/// layer.
///
/// Implementations own platform-specific access and parser integration.
/// Consumers must pass the complete [StorageFileEntry] and must not extract
/// [StorageFileEntry.resource.locator] and assume that it is a local path.
///
/// A completed result may contain null metadata fields when the file has no
/// embedded tags. A failed result is never a successful processing checkpoint.
abstract interface class AudioFileProcessor {
  Future<AudioFileProcessingResult> process(StorageFileEntry entry);
}
