import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/models/v6_audio_file_lookup.dart';
import 'package:local_music_player/features/media_library/domain/v6_track_segment_resolution.dart';
import 'package:local_music_player/features/media_library/domain/v6_track_segment_resolver.dart';

void main() {
  group('V6TrackSegmentResolver', () {
    late int nextId;
    late V6TrackSegmentResolver resolver;

    setUp(() {
      nextId = 0;
      resolver = V6TrackSegmentResolver(createId: () => 'generated-${nextId++}');
    });

    test('creates one Track and whole-file Segment when none exist', () {
      final result = resolver.resolve(
        audioFileId: 'audio-1',
        activeSegments: const [],
      );

      expect(result, isA<V6CreateWholeFileSegment>());
      final assignment =
          (result as V6CreateWholeFileSegment).assignment;
      expect(assignment.trackId, 'generated-0');
      expect(assignment.segmentId, 'generated-1');
      expect(assignment.createTrack, isTrue);
    });

    test('reuses existing whole-file Track and Segment identity', () {
      final result = resolver.resolve(
        audioFileId: 'audio-1',
        activeSegments: const [
          V6ActiveTrackAudioFileSegment(
            segmentId: 'segment-existing',
            trackId: 'track-existing',
            audioFileId: 'audio-1',
            cueSheetTrackId: null,
            startSample: null,
            endSample: null,
            createdAt: 1,
          ),
        ],
      );

      expect(result, isA<V6ReuseWholeFileSegment>());
      final assignment =
          (result as V6ReuseWholeFileSegment).toRegistrationAssignment();
      expect(assignment.trackId, 'track-existing');
      expect(assignment.segmentId, 'segment-existing');
      expect(assignment.createTrack, isFalse);
      expect(nextId, 0);
    });

    test('defers files with active CUE segments to the CUE workflow', () {
      final result = resolver.resolve(
        audioFileId: 'audio-cue',
        activeSegments: const [
          V6ActiveTrackAudioFileSegment(
            segmentId: 'cue-segment-1',
            trackId: 'track-1',
            audioFileId: 'audio-cue',
            cueSheetTrackId: 'cue-track-1',
            startSample: 0,
            endSample: 1000,
            createdAt: 1,
          ),
          V6ActiveTrackAudioFileSegment(
            segmentId: 'cue-segment-2',
            trackId: 'track-2',
            audioFileId: 'audio-cue',
            cueSheetTrackId: 'cue-track-2',
            startSample: 1000,
            endSample: null,
            createdAt: 1,
          ),
        ],
      );

      expect(result, isA<V6CueSegmentsRequireCueWorkflow>());
      expect(
        (result as V6CueSegmentsRequireCueWorkflow).segments,
        hasLength(2),
      );
      expect(nextId, 0);
    });

    test('rejects mixed whole-file and CUE active segments', () {
      final result = resolver.resolve(
        audioFileId: 'audio-1',
        activeSegments: const [
          V6ActiveTrackAudioFileSegment(
            segmentId: 'whole',
            trackId: 'track-whole',
            audioFileId: 'audio-1',
            cueSheetTrackId: null,
            startSample: null,
            endSample: null,
            createdAt: 1,
          ),
          V6ActiveTrackAudioFileSegment(
            segmentId: 'cue',
            trackId: 'track-cue',
            audioFileId: 'audio-1',
            cueSheetTrackId: 'cue-track',
            startSample: 0,
            endSample: null,
            createdAt: 2,
          ),
        ],
      );

      expect(result, isA<V6InvalidSegmentState>());
    });

    test('rejects segments belonging to another AudioFile', () {
      final result = resolver.resolve(
        audioFileId: 'audio-1',
        activeSegments: const [
          V6ActiveTrackAudioFileSegment(
            segmentId: 'segment-1',
            trackId: 'track-1',
            audioFileId: 'audio-2',
            cueSheetTrackId: null,
            startSample: null,
            endSample: null,
            createdAt: 1,
          ),
        ],
      );

      expect(result, isA<V6InvalidSegmentState>());
    });
  });
}
