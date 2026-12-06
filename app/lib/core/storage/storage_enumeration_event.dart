import 'storage_file_entry.dart';
import 'storage_resource_ref.dart';

/// Events emitted while enumerating a storage resource.
sealed class StorageEnumerationEvent {
  const StorageEnumerationEvent();
}

/// A file was discovered.
final class StorageFileDiscovered extends StorageEnumerationEvent {
  const StorageFileDiscovered(this.entry);

  final StorageFileEntry entry;
}

/// An error occurred while reading optional file metadata.
///
/// The file remains discovered even if some of its metadata is unavailable.
final class StorageFileMetadataError extends StorageEnumerationEvent {
  const StorageFileMetadataError({required this.file, required this.message});

  final StorageFileRef file;
  final String message;
}

/// An error occurred while enumerating a file or directory subtree.
final class StorageSubtreeError extends StorageEnumerationEvent {
  const StorageSubtreeError({required this.resource, required this.message});

  final StorageResourceRef resource;
  final String message;
}

/// Enumeration reached a terminal result.
final class StorageEnumerationFinished extends StorageEnumerationEvent {
  const StorageEnumerationFinished(this.coverage);

  final StorageEnumerationCoverage coverage;
}

/// Describes how completely the requested resource was enumerated.
enum StorageEnumerationCoverage { complete, partial, failed }
