import 'storage_resource_ref.dart';

/// A file discovered during storage enumeration.
final class StorageFileEntry {
  const StorageFileEntry({
    required this.resource,
    required this.displayName,
    this.relativePath,
    this.sizeBytes,
    this.modifiedAt,
    this.mimeType,
  });

  /// Reference to the discovered file.
  final StorageFileRef resource;

  /// Human-readable file name.
  final String displayName;

  /// Path relative to the enumerated folder, using '/' separators.
  ///
  /// Null for a single-file resource or when the relative path is unknown.
  final String? relativePath;

  /// File size in bytes, if available.
  final int? sizeBytes;

  /// Last modification time in UTC milliseconds, if available.
  final int? modifiedAt;

  /// MIME type, if provided by the platform.
  final String? mimeType;
}
