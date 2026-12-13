import '../../../core/database/models/v6_audio_file_lookup.dart';
import '../../../core/database/models/v6_audio_file_registration.dart';

sealed class V6TrackSegmentResolution {
  const V6TrackSegmentResolution();
}

/// An existing whole-file Segment is the stable assignment for this AudioFile.
class V6ReuseWholeFileSegment extends V6TrackSegmentResolution {
  const V6ReuseWholeFileSegment({
    required this.trackId,
    required this.segmentId,
  });

  final String trackId;
  final String segmentId;

  V6TrackSegmentAssignment toRegistrationAssignment() =>
      V6TrackSegmentAssignment(
        trackId: trackId,
        segmentId: segmentId,
        createTrack: false,
      );
}

/// No active Segment exists, so an ordinary audio file can get a new Track.
class V6CreateWholeFileSegment extends V6TrackSegmentResolution {
  const V6CreateWholeFileSegment(this.assignment);

  final V6TrackSegmentAssignment assignment;
}

/// Active CUE segments already define the playable Tracks for this file.
/// The ordinary whole-file registration path must not create another Segment.
class V6CueSegmentsRequireCueWorkflow extends V6TrackSegmentResolution {
  const V6CueSegmentsRequireCueWorkflow(this.segments);

  final List<V6ActiveTrackAudioFileSegment> segments;
}

/// The database returned a state that violates the v6 segment invariants.
class V6InvalidSegmentState extends V6TrackSegmentResolution {
  const V6InvalidSegmentState(this.reason);

  final String reason;
}
