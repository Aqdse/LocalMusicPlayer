import '../../../core/database/contracts/v6_audio_file_lookup_repository.dart';
import '../../../core/database/contracts/v6_audio_file_registration_repository.dart';
import '../../../core/database/models/v6_audio_file_lookup.dart';
import '../../../core/database/models/v6_audio_file_registration.dart';
import '../domain/v6_track_segment_resolution.dart';
import '../domain/v6_track_segment_resolver.dart';

/// Coordinates one processed physical-file observation against the isolated v6
/// database contracts. It does not own enumeration, ScanRun lifecycle or UI.
class V6AudioFileRegistrationCoordinator {
  V6AudioFileRegistrationCoordinator({
    required this._lookupRepository,
    required this._registrationRepository,
    required this._segmentResolver,
    required this._createId,
  });

  final V6AudioFileLookupRepository _lookupRepository;
  final V6AudioFileRegistrationRepository _registrationRepository;
  final V6TrackSegmentResolver _segmentResolver;
  final String Function() _createId;

  Future<V6AudioFileRegistrationOutcome> registerObservation({
    required String sourceId,
    required String scanId,
    required String locationUri,
    required String normalizedUri,
    required String? relativePath,
    required int observedAt,
    required int updatedAt,
    required V6AudioFileTechnicalSnapshot technical,
    required bool processingCompleted,
    V6AudioFileMetadataSnapshot? metadata,
    String? confirmedAudioFileId,
  }) async {
    // A changed URI is not proof of identity. Only reuse an AudioFile across
    // locations when an upstream scanner decision explicitly confirms it.
    if (confirmedAudioFileId != null &&
        confirmedAudioFileId.trim().isEmpty) {
      throw ArgumentError.value(
        confirmedAudioFileId,
        'confirmedAudioFileId',
        'Must not be empty.',
      );
    }
    final current = confirmedAudioFileId == null
        ? await _lookupRepository.findCurrentByNormalizedUri(normalizedUri)
        : await _lookupRepository.findCurrentForAudioFile(
            confirmedAudioFileId,
          );
    if (confirmedAudioFileId != null && current == null) {
      throw StateError(
        'Cannot move confirmed AudioFile $confirmedAudioFileId because it '
        'has no current location.',
      );
    }
    final audioFileId =
        confirmedAudioFileId ?? current?.audioFileId ?? _nextId('AudioFile');
    final activeSegments = processingCompleted
        ? await _lookupRepository.getActiveSegmentsForAudioFile(audioFileId)
        : const <V6ActiveTrackAudioFileSegment>[];

    V6TrackSegmentResolution? resolution;
    V6TrackSegmentAssignment? assignment;
    if (processingCompleted) {
      final resolved = _segmentResolver.resolve(
        audioFileId: audioFileId,
        activeSegments: activeSegments,
      );
      resolution = resolved;
      switch (resolved) {
        case V6CreateWholeFileSegment(assignment: final resolved):
          assignment = resolved;
          break;
        case V6ReuseWholeFileSegment(
          trackId: final trackId,
          segmentId: final segmentId,
        ):
          assignment = V6TrackSegmentAssignment(
            trackId: trackId,
            segmentId: segmentId,
            createTrack: false,
          );
          break;
        case V6CueSegmentsRequireCueWorkflow():
          // Existing CUE mappings own playback segmentation. Never add a
          // competing whole-file Segment from the ordinary scanner path.
          break;
        case V6InvalidSegmentState():
          throw StateError(
            'Invalid v6 Segment state for AudioFile $audioFileId.',
          );
      }
    }

    final result = await _registrationRepository.registerFile(
      V6AudioFileRegistrationRequest(
        audioFileId: audioFileId,
        sourceId: sourceId,
        scanId: scanId,
        locationUri: locationUri,
        normalizedUri: normalizedUri,
        expectedCurrentLocationId: current?.locationId,
        newLocationId: current == null || current.normalizedUri != normalizedUri
            ? _nextId('Location')
            : null,
        relativePath: relativePath,
        observedAt: observedAt,
        updatedAt: updatedAt,
        technical: technical,
        metadata: metadata,
        processingCompleted: processingCompleted,
        trackAssignment: assignment,
      ),
    );

    return V6AudioFileRegistrationOutcome(
      audioFileId: audioFileId,
      existingLocation: current,
      segmentResolution: resolution,
      registration: result,
    );
  }

  String _nextId(String kind) {
    final id = _createId();
    if (id.trim().isEmpty) {
      throw StateError('ID provider returned an empty $kind ID.');
    }
    return id;
  }
}

/// Preserves the lookup and segment decision alongside the atomic DB result so
/// Scanner can report diagnostics without repeating identity resolution.
class V6AudioFileRegistrationOutcome {
  const V6AudioFileRegistrationOutcome({
    required this.audioFileId,
    required this.existingLocation,
    required this.segmentResolution,
    required this.registration,
  });

  final String audioFileId;
  final V6CurrentAudioFileLocation? existingLocation;
  final V6TrackSegmentResolution? segmentResolution;
  final V6AudioFileRegistrationResult registration;

  bool get isSuccessful => registration is V6AudioFileRegistrationSuccess;
}
