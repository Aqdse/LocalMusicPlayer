enum MediaLibrarySourceType { folder, singleFile }

enum MediaLibrarySourceAccessStatus {
  available,
  unavailable,
  permissionDenied,
}

class MediaLibrarySource {
  const MediaLibrarySource({
    required this.sourceId,
    required this.sourceUri,
    required this.normalizedSourceUri,
    required this.displayName,
    required this.sourceType,
    required this.accessStatus,
    required this.isEnabled,
    required this.platformAccessDataJson,
    required this.addedAt,
  });

  final String sourceId;
  final String sourceUri;
  final String normalizedSourceUri;
  final String displayName;
  final MediaLibrarySourceType sourceType;
  final MediaLibrarySourceAccessStatus accessStatus;
  final bool isEnabled;
  final String? platformAccessDataJson;
  final int addedAt;
}

enum SourceAddOutcome { added, cancelled, uriConflict }

class SourceAddResult {
  const SourceAddResult({required this.outcome, this.source});

  final SourceAddOutcome outcome;
  final MediaLibrarySource? source;
}

enum SourceRepickOutcome {
  updatedExisting,
  addedAsNewSource,
  cancelled,
  identityUnknown,
  sourceNotFound,
  uriConflict,
}

class SourceRepickResult {
  const SourceRepickResult({required this.outcome, this.source});

  final SourceRepickOutcome outcome;
  final MediaLibrarySource? source;
}
