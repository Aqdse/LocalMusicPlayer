import '../../../core/database/models/v6_audio_file_lookup.dart';
import '../../../core/database/models/v6_audio_file_registration.dart';
import 'v6_track_segment_resolution.dart';

/// Resolves an AudioFile's existing v6 segment state before registration.
///
/// This resolver deliberately does not compare metadata, filenames, paths or
/// fingerprints to merge logical Tracks. It only reuses persisted segment
/// identity for the same AudioFile.
class V6TrackSegmentResolver {
  V6TrackSegmentResolver({required String Function() createId})
    : _createId = createId;

  final String Function() _createId;

  V6TrackSegmentResolution resolve({
    required String audioFileId,
    required List<V6ActiveTrackAudioFileSegment> activeSegments,
  }) {
    if (audioFileId.trim().isEmpty) {
      return const V6InvalidSegmentState('AudioFile ID is empty.');
    }

    if (activeSegments.any(
      (segment) =>
          segment.audioFileId != audioFileId ||
          segment.segmentId.trim().isEmpty ||
          segment.trackId.trim().isEmpty,
    )) {
      return const V6InvalidSegmentState(
        'Active Segment does not belong to the requested AudioFile.',
      );
    }

    final cueSegments = activeSegments
        .where((segment) => segment.isCueSegment)
        .toList(growable: false);
    final wholeFileSegments = activeSegments
        .where((segment) => segment.isWholeFile)
        .toList(growable: false);

    if (cueSegments.isNotEmpty && wholeFileSegments.isNotEmpty) {
      return const V6InvalidSegmentState(
        'Whole-file and CUE Segments are active for the same AudioFile.',
      );
    }

    if (cueSegments.isNotEmpty) {
      return V6CueSegmentsRequireCueWorkflow(cueSegments);
    }

    if (wholeFileSegments.length > 1) {
      return const V6InvalidSegmentState(
        'More than one active whole-file Segment exists.',
      );
    }

    if (wholeFileSegments.length == 1) {
      final segment = wholeFileSegments.single;
      return V6ReuseWholeFileSegment(
        trackId: segment.trackId,
        segmentId: segment.segmentId,
      );
    }

    final trackId = _createId();
    final segmentId = _createId();
    if (trackId.trim().isEmpty ||
        segmentId.trim().isEmpty ||
        trackId == segmentId) {
      return const V6InvalidSegmentState(
        'ID generator returned invalid Track/Segment identifiers.',
      );
    }

    return V6CreateWholeFileSegment(
      V6TrackSegmentAssignment(
        trackId: trackId,
        segmentId: segmentId,
        createTrack: true,
      ),
    );
  }
}
