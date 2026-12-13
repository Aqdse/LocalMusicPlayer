import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/v6_audio_file_lookup_repository.dart';
import 'package:local_music_player/core/database/contracts/v6_audio_file_registration_repository.dart';
import 'package:local_music_player/core/database/models/v6_audio_file_lookup.dart';
import 'package:local_music_player/core/database/models/v6_audio_file_registration.dart';
import 'package:local_music_player/features/media_library/domain/v6_track_segment_resolution.dart';
import 'package:local_music_player/features/media_library/domain/v6_track_segment_resolver.dart';
import 'package:local_music_player/features/media_library/scanner/v6_audio_file_registration_coordinator.dart';

void main() {
  group('V6AudioFileRegistrationCoordinator', () {
    late _Lookup lookup;
    late _Registration registration;
    late int nextId;
    late V6AudioFileRegistrationCoordinator coordinator;

    setUp(() {
      lookup = _Lookup();
      registration = _Registration();
      nextId = 0;
      coordinator = V6AudioFileRegistrationCoordinator(
        lookupRepository: lookup,
        registrationRepository: registration,
        segmentResolver: V6TrackSegmentResolver(
          createId: () => 'generated-${nextId++}',
        ),
        createId: () => 'physical-${nextId++}',
      );
    });

    test(
      'creates a new AudioFile, Location, Track and whole-file Segment',
      () async {
        final outcome = await coordinator.registerObservation(
          sourceId: 'source-a',
          scanId: 'scan-a',
          locationUri: 'file:///music/a.flac',
          normalizedUri: 'file:///music/a.flac',
          relativePath: 'a.flac',
          observedAt: 10,
          updatedAt: 10,
          technical: _technical,
          processingCompleted: true,
        );

        expect(outcome.audioFileId, 'physical-0');
        expect(registration.request!.expectedCurrentLocationId, isNull);
        expect(registration.request!.newLocationId, 'physical-3');
        expect(registration.request!.trackAssignment!.trackId, 'generated-1');
        expect(registration.request!.trackAssignment!.segmentId, 'generated-2');
        expect(registration.request!.trackAssignment!.createTrack, isTrue);
        expect(outcome.segmentResolution, isA<V6CreateWholeFileSegment>());
      },
    );

    test('reuses global AudioFile and Location for a second Source', () async {
      lookup.current = const V6CurrentAudioFileLocation(
        audioFileId: 'audio-shared',
        locationId: 'location-shared',
        locationUri: 'file:///music/a.flac',
        normalizedUri: 'file:///music/a.flac',
      );
      lookup.segments = const [
        V6ActiveTrackAudioFileSegment(
          segmentId: 'segment-shared',
          trackId: 'track-shared',
          audioFileId: 'audio-shared',
          cueSheetTrackId: null,
          startSample: null,
          endSample: null,
          createdAt: 1,
        ),
      ];

      final outcome = await coordinator.registerObservation(
        sourceId: 'source-b',
        scanId: 'scan-b',
        locationUri: 'file:///music/a.flac',
        normalizedUri: 'file:///music/a.flac',
        relativePath: 'a.flac',
        observedAt: 20,
        updatedAt: 20,
        technical: _technical,
        processingCompleted: true,
      );

      expect(outcome.audioFileId, 'audio-shared');
      expect(
        registration.request!.expectedCurrentLocationId,
        'location-shared',
      );
      expect(registration.request!.newLocationId, isNull);
      expect(registration.request!.trackAssignment!.trackId, 'track-shared');
      expect(
        registration.request!.trackAssignment!.segmentId,
        'segment-shared',
      );
      expect(registration.request!.trackAssignment!.createTrack, isFalse);
      expect(nextId, 0);
    });

    test(
      'does not create a whole-file Segment over active CUE segments',
      () async {
        lookup.current = const V6CurrentAudioFileLocation(
          audioFileId: 'audio-cue',
          locationId: 'location-cue',
          locationUri: 'file:///music/mix.flac',
          normalizedUri: 'file:///music/mix.flac',
        );
        lookup.segments = const [
          V6ActiveTrackAudioFileSegment(
            segmentId: 'cue-segment',
            trackId: 'cue-track',
            audioFileId: 'audio-cue',
            cueSheetTrackId: 'cue-sheet-track',
            startSample: 0,
            endSample: 100,
            createdAt: 1,
          ),
        ];

        final outcome = await coordinator.registerObservation(
          sourceId: 'source-a',
          scanId: 'scan-a',
          locationUri: 'file:///music/mix.flac',
          normalizedUri: 'file:///music/mix.flac',
          relativePath: 'mix.flac',
          observedAt: 20,
          updatedAt: 20,
          technical: _technical,
          processingCompleted: true,
        );

        expect(registration.request!.trackAssignment, isNull);
        expect(
          outcome.segmentResolution,
          isA<V6CueSegmentsRequireCueWorkflow>(),
        );
      },
    );

    test(
      'does not assign Track or Segment when processing is incomplete',
      () async {
        final outcome = await coordinator.registerObservation(
          sourceId: 'source-a',
          scanId: 'scan-a',
          locationUri: 'file:///music/a.flac',
          normalizedUri: 'file:///music/a.flac',
          relativePath: 'a.flac',
          observedAt: 10,
          updatedAt: 10,
          technical: _technical,
          processingCompleted: false,
        );

        expect(registration.request!.trackAssignment, isNull);
        expect(registration.request!.processingCompleted, isFalse);
        expect(outcome.segmentResolution, isNull);
      },
    );

    test('rejects a confirmed move when the AudioFile has no current location',
        () async {
      await expectLater(
        coordinator.registerObservation(
          sourceId: 'source-a',
          scanId: 'scan-a',
          locationUri: 'file:///music/new-name.flac',
          normalizedUri: 'file:///music/new-name.flac',
          relativePath: 'new-name.flac',
          observedAt: 20,
          updatedAt: 20,
          technical: _technical,
          processingCompleted: true,
          confirmedAudioFileId: 'audio-missing',
        ),
        throwsA(isA<StateError>()),
      );
      expect(registration.request, isNull);
    });
  });
}
const _technical = V6AudioFileTechnicalSnapshot(
  fileSize: 100,
  modifiedAt: 5,
  format: 'flac',
  codec: 'flac',
  durationMs: 1000,
  bitrate: 800000,
  sampleRate: 44100,
  totalSamples: 44100,
  channels: 2,
  bitDepth: 16,
);

class _Lookup implements V6AudioFileLookupRepository {
  V6CurrentAudioFileLocation? current;
  List<V6ActiveTrackAudioFileSegment> segments = const [];

  @override
  Future<V6CurrentAudioFileLocation?> findCurrentByNormalizedUri(
    String normalizedUri,
  ) async => current;

  @override
  Future<V6CurrentAudioFileLocation?> findCurrentForAudioFile(
    String audioFileId,
  ) async =>
      current?.audioFileId == audioFileId ? current : null;

  @override
  Future<V6SourceAudioFileLocation?> findCurrentForSourceLocation({
    required String sourceId,
    required String normalizedUri,
  }) async => null;

  @override
  Future<List<V6ActiveTrackAudioFileSegment>> getActiveSegmentsForAudioFile(
    String audioFileId,
  ) async => segments;
}

class _Registration implements V6AudioFileRegistrationRepository {
  V6AudioFileRegistrationRequest? request;

  @override
  Future<V6AudioFileRegistrationResult> registerFile(
    V6AudioFileRegistrationRequest request,
  ) async {
    this.request = request;
    return V6AudioFileRegistrationSuccess(
      audioFileId: request.audioFileId,
      locationId: request.expectedCurrentLocationId ?? request.newLocationId!,
      audioFileCreated: request.expectedCurrentLocationId == null,
      locationAction: request.expectedCurrentLocationId == null
          ? V6AudioFileLocationAction.created
          : V6AudioFileLocationAction.reused,
      associationCreated: true,
      metadataAction: V6AudioFileMetadataAction.notProvided,
      checkpointRecorded: request.processingCompleted,
    );
  }
}
