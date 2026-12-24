/// A filesystem observation reported by a platform Storage adapter.
enum StorageChangeKind { created, modified, deleted, moved, unknown }

final class StorageChangeEvent {
  const StorageChangeEvent({required this.kind, required this.path});

  final StorageChangeKind kind;
  final String path;
}

/// Watches a selected Storage resource for changes.
///
/// A stream error or normal completion means continuity is lost. Consumers
/// must invalidate change history in either case; they must never interpret
/// stream completion as proof that no changes occurred.
abstract interface class StorageChangeMonitor {
  Stream<StorageChangeEvent> watch(String locator);
}

/// Optional capability implemented by platforms that can monitor changes.
/// StorageService itself remains compatible with platforms without watchers.
abstract interface class StorageChangeMonitorProvider {
  StorageChangeMonitor get changeMonitor;
}
