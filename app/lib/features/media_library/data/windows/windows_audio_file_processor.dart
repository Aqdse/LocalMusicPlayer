import 'dart:io';

import '../../core/audio_file_inspector.dart';
import '../../core/audio_file_processor.dart';
import '../../core/audio_metadata_reader.dart';
import '../../domain/audio_file_processing_result.dart';
import '../../../../core/storage/storage_file_entry.dart';

/// Windows adapter for the existing path-based audio parsers.
///
/// This is deliberately platform-specific. Scanner code must depend on the
/// AudioFileProcessor contract instead of extracting a Storage locator itself.
final class WindowsAudioFileProcessor implements AudioFileProcessor {
  const WindowsAudioFileProcessor({
    required AudioFileInspector inspector,
    required AudioMetadataReader metadataReader,
  }) : _inspector = inspector,
       _metadataReader = metadataReader;

  final AudioFileInspector _inspector;
  final AudioMetadataReader _metadataReader;

  @override
  Future<AudioFileProcessingResult> process(StorageFileEntry entry) async {
    // A Windows Storage locator is a local Windows path. This conversion is
    // intentionally confined to this adapter and must not be copied to the
    // platform-neutral Scanner.
    final path = entry.resource.locator;

    late final AudioFileInspection inspection;
    try {
      inspection = await _inspector.inspect(path);
    } on FileSystemException catch (error, stackTrace) {
      return AudioFileProcessingResult.failed(
        failure: AudioFileProcessingFailure.resourceUnavailable,
        diagnosticDetails: 'INSPECT: $error\n$stackTrace',
      );
    } catch (error, stackTrace) {
      return AudioFileProcessingResult.failed(
        failure: AudioFileProcessingFailure.inspectionFailed,
        diagnosticDetails: 'INSPECT: $error\n$stackTrace',
      );
    }

    try {
      final metadata = await _metadataReader.readMetadata(path);
      return AudioFileProcessingResult.completed(
        technicalProperties: inspection.properties,
        metadata: metadata,
      );
    } on FileSystemException catch (error, stackTrace) {
      return AudioFileProcessingResult.failed(
        failure: AudioFileProcessingFailure.resourceUnavailable,
        technicalProperties: inspection.properties,
        diagnosticDetails: 'METADATA: $error\n$stackTrace',
      );
    } catch (error, stackTrace) {
      return AudioFileProcessingResult.failed(
        failure: AudioFileProcessingFailure.metadataReadFailed,
        technicalProperties: inspection.properties,
        diagnosticDetails: 'METADATA: $error\n$stackTrace',
      );
    }
  }
}
