import 'storage_enumeration_event.dart';
import 'storage_resource_ref.dart';

/// Enumerates files in a storage resource.
///
/// Enumeration is generic: this interface does not filter by file extension,
/// MIME type, or audio format.
///
/// Implementations must support both folder and single-file resources.
abstract interface class StorageReader {
  /// Enumerates [resource] and emits discovery, error, and completion events.
  ///
  /// For a folder, the implementation enumerates its contents recursively.
  /// For a single file, it emits that file as a discovered entry.
  ///
  /// A normally completed enumeration must emit exactly one
  /// [StorageEnumerationFinished] event.
  ///
  /// Cancelling the stream subscription must stop further enumeration.
  /// A cancelled enumeration does not need to emit a completion event.
  Stream<StorageEnumerationEvent> enumerate(StorageResourceRef resource);
}
