import 'package:drift/drift.dart';

import '../models/v6_audio_file_lookup.dart';
import '../schema_v6_database.dart';

/// Read-only lookup operations for v6 Scanner orchestration.
class V6AudioFileLookupDao extends DatabaseAccessor<SchemaV6Database> {
  V6AudioFileLookupDao(super.attachedDatabase);

  Future<V6CurrentAudioFileLocation?> findCurrentByNormalizedUri(
    String normalizedUri,
  ) async {
    final row = await attachedDatabase.customSelect(
      '''
      SELECT
        audio_file_id,
        location_id,
        location_uri,
        normalized_uri
      FROM audio_file_locations
      WHERE normalized_uri = ?
        AND is_current = 1
      LIMIT 1
      ''',
      variables: [Variable.withString(normalizedUri)],
    ).getSingleOrNull();

    if (row == null) return null;
    return V6CurrentAudioFileLocation(
      audioFileId: row.read<String>('audio_file_id'),
      locationId: row.read<String>('location_id'),
      locationUri: row.read<String>('location_uri'),
      normalizedUri: row.read<String>('normalized_uri'),
    );
  }

  Future<V6CurrentAudioFileLocation?> findCurrentForAudioFile(
    String audioFileId,
  ) async {
    final row = await attachedDatabase.customSelect(
      '''
      SELECT
        audio_file_id,
        location_id,
        location_uri,
        normalized_uri
      FROM audio_file_locations
      WHERE audio_file_id = ?
        AND is_current = 1
      LIMIT 1
      ''',
      variables: [Variable.withString(audioFileId)],
    ).getSingleOrNull();

    if (row == null) return null;
    return V6CurrentAudioFileLocation(
      audioFileId: row.read<String>('audio_file_id'),
      locationId: row.read<String>('location_id'),
      locationUri: row.read<String>('location_uri'),
      normalizedUri: row.read<String>('normalized_uri'),
    );
  }

  Future<V6SourceAudioFileLocation?> findCurrentForSourceLocation({
    required String sourceId,
    required String normalizedUri,
  }) async {
    final row = await attachedDatabase.customSelect(
      '''
      SELECT
        afl.audio_file_id,
        afl.location_id,
        afl.location_uri,
        afl.normalized_uri,
        saf.relative_path,
        saf.first_seen_at,
        saf.last_seen_at,
        saf.last_scan_id,
        saf.presence_status
      FROM audio_file_locations AS afl
      INNER JOIN source_audio_files AS saf
        ON saf.location_id = afl.location_id
       AND saf.audio_file_id = afl.audio_file_id
      WHERE saf.source_id = ?
        AND afl.normalized_uri = ?
        AND afl.is_current = 1
      LIMIT 1
      ''',
      variables: [
        Variable.withString(sourceId),
        Variable.withString(normalizedUri),
      ],
    ).getSingleOrNull();

    if (row == null) return null;
    return V6SourceAudioFileLocation(
      audioFileId: row.read<String>('audio_file_id'),
      locationId: row.read<String>('location_id'),
      locationUri: row.read<String>('location_uri'),
      normalizedUri: row.read<String>('normalized_uri'),
      relativePath: row.read<String?>('relative_path'),
      firstSeenAt: row.read<int>('first_seen_at'),
      lastSeenAt: row.read<int>('last_seen_at'),
      lastScanId: row.read<String?>('last_scan_id'),
      presenceStatus: row.read<String>('presence_status'),
    );
  }

  Future<List<V6ActiveTrackAudioFileSegment>> getActiveSegmentsForAudioFile(
    String audioFileId,
  ) async {
    final rows = await attachedDatabase.customSelect(
      '''
      SELECT
        segment_id,
        track_id,
        audio_file_id,
        cue_sheet_track_id,
        start_sample,
        end_sample,
        created_at
      FROM track_audio_file_segments
      WHERE audio_file_id = ?
        AND is_active = 1
      ORDER BY created_at, segment_id
      ''',
      variables: [Variable.withString(audioFileId)],
    ).get();

    return rows
        .map(
          (row) => V6ActiveTrackAudioFileSegment(
            segmentId: row.read<String>('segment_id'),
            trackId: row.read<String>('track_id'),
            audioFileId: row.read<String>('audio_file_id'),
            cueSheetTrackId: row.read<String?>('cue_sheet_track_id'),
            startSample: row.read<int?>('start_sample'),
            endSample: row.read<int?>('end_sample'),
            createdAt: row.read<int>('created_at'),
          ),
        )
        .toList(growable: false);
  }
}
