import 'package:drift/drift.dart';

import '../schema_v6_database.dart';

/// Persistence operations for playable Track-to-AudioFile segments.
///
/// This DAO is deliberately bound to [SchemaV6Database]. It must not be
/// attached to the v5 [AppDatabase] runtime.
class TrackAudioFileSegmentsDao extends DatabaseAccessor<SchemaV6Database> {
  TrackAudioFileSegmentsDao(super.attachedDatabase);

  Future<TrackAudioFileSegment?> getById(String segmentId) {
    return (attachedDatabase.select(
      attachedDatabase.trackAudioFileSegments,
    )..where((segment) => segment.segmentId.equals(segmentId))).getSingleOrNull();
  }

  Future<List<TrackAudioFileSegment>> getActiveForTrack(String trackId) {
    return (attachedDatabase.select(attachedDatabase.trackAudioFileSegments)
          ..where(
            (segment) =>
                segment.trackId.equals(trackId) & segment.isActive.equals(1),
          )
          ..orderBy([
            (segment) => OrderingTerm.asc(segment.createdAt),
            (segment) => OrderingTerm.asc(segment.segmentId),
          ]))
        .get();
  }

  Future<List<TrackAudioFileSegment>> getActiveForAudioFile(
    String audioFileId,
  ) {
    return (attachedDatabase.select(attachedDatabase.trackAudioFileSegments)
          ..where(
            (segment) =>
                segment.audioFileId.equals(audioFileId) &
                segment.isActive.equals(1),
          )
          ..orderBy([
            (segment) => OrderingTerm.asc(segment.createdAt),
            (segment) => OrderingTerm.asc(segment.segmentId),
          ]))
        .get();
  }

  Future<int> createSegment({
    required String segmentId,
    required String trackId,
    required String audioFileId,
    required String? cueSheetTrackId,
    required int? startSample,
    required int? endSample,
    required int createdAt,
  }) {
    return attachedDatabase
        .into(attachedDatabase.trackAudioFileSegments)
        .insert(
          TrackAudioFileSegmentsCompanion.insert(
            segmentId: segmentId,
            trackId: trackId,
            audioFileId: audioFileId,
            cueSheetTrackId: Value(cueSheetTrackId),
            startSample: Value(startSample),
            endSample: Value(endSample),
            createdAt: createdAt,
          ),
        );
  }

  Future<int> setActive({
    required String segmentId,
    required bool isActive,
  }) {
    return (attachedDatabase.update(
      attachedDatabase.trackAudioFileSegments,
    )..where((segment) => segment.segmentId.equals(segmentId))).write(
      TrackAudioFileSegmentsCompanion(
        isActive: Value(isActive ? 1 : 0),
      ),
    );
  }
}
