import '../models/track_audio_file_segment_record.dart';

/// Reads and persists playable Track-to-Audio-File segment relationships.
///
/// AudioFile identity and file locations remain independent of Track identity.
/// A normal audio file is playable through a whole-file segment; CUE-backed
/// files may expose multiple segments over the same AudioFile.
abstract interface class TrackAudioFileSegmentRepository {
  Future<TrackAudioFileSegmentRecord?> getById(String segmentId);

  /// Returns active playable segments belonging to [trackId].
  ///
  /// The result order is implementation-defined. Callers that need album/CUE
  /// order must apply the ordering supplied by the relevant collection model.
  Future<List<TrackAudioFileSegmentRecord>> getActiveForTrack(
    String trackId,
  );

  /// Returns active segments backed by [audioFileId].
  Future<List<TrackAudioFileSegmentRecord>> getActiveForAudioFile(
    String audioFileId,
  );

  /// Creates a whole-file or CUE-backed playable segment.
  ///
  /// Whole-file segments require null CUE ID and null sample boundaries.
  /// CUE-backed segments require a CUE track ID and a non-negative start
  /// sample; endSample, when present, must be greater than startSample.
  /// Database constraints remain the final authority for these invariants.
  Future<void> createSegment({
    required String segmentId,
    required String trackId,
    required String audioFileId,
    required String? cueSheetTrackId,
    required int? startSample,
    required int? endSample,
    required int createdAt,
  });

  /// Activates or deactivates a segment without deleting its identity.
  ///
  /// Returns false when [segmentId] does not exist.
  Future<bool> setActive({
    required String segmentId,
    required bool isActive,
  });
}
