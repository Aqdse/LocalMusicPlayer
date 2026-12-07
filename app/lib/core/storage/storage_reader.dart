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
  /// Every enumeration that is not cancelled by its consumer must emit
  /// exactly one [StorageEnumerationFinished] event before the stream closes.
  ///
  /// The terminal event must describe the final enumeration coverage:
  /// [StorageEnumerationCoverage.complete] when enumeration succeeds fully,
  /// [StorageEnumerationCoverage.partial] when some resources cannot be
  /// enumerated, and [StorageEnumerationCoverage.failed] when enumeration
  /// cannot produce a usable result.
  ///
  /// Operational errors must be reported through enumeration events and
  /// the terminal coverage, not through the stream error channel.
  ///
  /// Cancelling the stream subscription must stop further enumeration.
  /// A cancelled enumeration does not need to emit a completion event.
  Stream<StorageEnumerationEvent> enumerate(StorageResourceRef resource);
}
