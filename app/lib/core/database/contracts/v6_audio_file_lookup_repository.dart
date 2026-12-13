import '../models/v6_audio_file_lookup.dart';

/// Read operations required by the isolated v6 scan orchestration.
abstract interface class V6AudioFileLookupRepository {
  /// Resolves the current physical AudioFile location by normalized URI.
  ///
  /// This lookup is global across Sources because one physical file may be
  /// referenced by several Sources. Historical locations are excluded.
  Future<V6CurrentAudioFileLocation?> findCurrentByNormalizedUri(
    String normalizedUri,
  );

  /// Resolves an AudioFile's current location after identity has been confirmed
  /// by a higher-level scanner decision. This supports safe moves without
  /// treating a new URI as proof that two observations are the same file.
  Future<V6CurrentAudioFileLocation?> findCurrentForAudioFile(
    String audioFileId,
  );

  /// Resolves the current AudioFile association for a Source/location pair.
  ///
  /// Historical locations and associations belonging to other Sources are
  /// excluded. Returns null when this Source has not observed the location.
  Future<V6SourceAudioFileLocation?> findCurrentForSourceLocation({
    required String sourceId,
    required String normalizedUri,
  });

  /// Returns every active segment for the physical AudioFile.
  ///
  /// The caller must not infer a whole-file segment when this list contains
  /// CUE segments. A physical file may have several active CUE segments.
  Future<List<V6ActiveTrackAudioFileSegment>> getActiveSegmentsForAudioFile(
    String audioFileId,
  );
}
