/// Base type for a resource selected or discovered by the Storage layer.
///
/// A locator identifies a resource using the platform's native addressing
/// scheme. A normalized locator is the Storage layer's canonical form used
/// for comparisons and persistence.
///
/// These values are not resource identities: in particular, a file locator
/// may change when the file is moved.
sealed class StorageResourceRef {
  const StorageResourceRef({
    required this.locator,
    required this.normalizedLocator,
  });

  /// Platform-specific locator of the resource.
  final String locator;

  /// Storage-normalized locator used for comparisons and persistence.
  final String normalizedLocator;
}

/// Reference to a folder-like storage resource.
final class StorageFolderRef extends StorageResourceRef {
  const StorageFolderRef({
    required super.locator,
    required super.normalizedLocator,
  });
}

/// Reference to a single file-like storage resource.
final class StorageFileRef extends StorageResourceRef {
  const StorageFileRef({
    required super.locator,
    required super.normalizedLocator,
  });
}
