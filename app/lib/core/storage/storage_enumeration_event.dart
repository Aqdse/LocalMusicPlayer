import 'storage_file_entry.dart';
import 'storage_resource_ref.dart';

/// Events emitted while enumerating a storage resource.
sealed class StorageEnumerationEvent {
  const StorageEnumerationEvent();
}

/// A file was discovered.
///
/// This event must be emitted even when some or all optional file metadata
/// cannot be read. In that case, unavailable metadata fields in [entry]
/// must be null.
final class StorageFileDiscovered extends StorageEnumerationEvent {
  const StorageFileDiscovered(this.entry);

  final StorageFileEntry entry;
}

/// An error occurred while reading optional file metadata.
///
/// This event is additional to [StorageFileDiscovered], not a replacement
/// for it. When metadata reading fails for a discovered file, the
/// [StorageFileDiscovered] event must be emitted first.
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
///
/// Exactly one terminal event must be emitted for every enumeration
/// that is not cancelled by its consumer.
final class StorageEnumerationFinished extends StorageEnumerationEvent {
  const StorageEnumerationFinished(this.coverage);

  final StorageEnumerationCoverage coverage;
}

/// Describes how completely the requested resource was enumerated.
enum StorageEnumerationCoverage { complete, partial, failed }
