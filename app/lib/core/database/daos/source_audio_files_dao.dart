import 'package:drift/drift.dart';

import '../database.dart';
import '../models/source_audio_file_scan_state_record.dart';

class SourceAudioFilesDao extends DatabaseAccessor<AppDatabase> {
  SourceAudioFilesDao(super.attachedDatabase);

  /// Returns all Audio File associations belonging to a source.
  Future<List<SourceAudioFile>> getForSource(String sourceId) {
    return (attachedDatabase.select(attachedDatabase.sourceAudioFiles)
          ..where((item) => item.sourceId.equals(sourceId))
          ..orderBy([
            (item) => OrderingTerm.asc(item.firstSeenAt),
            (item) => OrderingTerm.asc(item.locationId),
          ]))
        .get();
  }

  /// Returns all source associations for an Audio File Object.
  Future<List<SourceAudioFile>> getForAudioFile(String audioFileId) {
    return (attachedDatabase.select(attachedDatabase.sourceAudioFiles)
          ..where((item) => item.audioFileId.equals(audioFileId))
          ..orderBy([
            (item) => OrderingTerm.asc(item.firstSeenAt),
            (item) => OrderingTerm.asc(item.sourceId),
          ]))
        .get();
  }

  /// Finds scan state by source and normalized URI in one SQL query.
  ///
  /// Only a current location can match. A null result means the source
  /// has no association with that current location.
  Future<SourceAudioFileScanStateRecord?> getScanStateForLocation({
    required String sourceId,
    required String normalizedUri,
  }) async {
    final row = await attachedDatabase
        .customSelect(
          '''
          SELECT
            saf.source_id AS source_id,
            saf.audio_file_id AS audio_file_id,
            saf.location_id AS location_id,
            saf.last_scan_id AS last_scan_id,
            af.file_size AS file_size,
            af.modified_at AS modified_at
          FROM source_audio_files AS saf
          INNER JOIN audio_file_locations AS afl
            ON afl.location_id = saf.location_id
            AND afl.audio_file_id = saf.audio_file_id
            AND afl.is_current = 1
          INNER JOIN audio_files AS af
            ON af.audio_file_id = saf.audio_file_id
          WHERE saf.source_id = ?
            AND afl.normalized_uri = ?
          LIMIT 1
          ''',
          variables: [
            Variable<String>(sourceId),
            Variable<String>(normalizedUri),
          ],
          readsFrom: {
            attachedDatabase.sourceAudioFiles,
            attachedDatabase.audioFileLocations,
            attachedDatabase.audioFiles,
          },
        )
        .getSingleOrNull();

    if (row == null) return null;

    return SourceAudioFileScanStateRecord(
      sourceId: row.read<String>('source_id'),
      audioFileId: row.read<String>('audio_file_id'),
      locationId: row.read<String>('location_id'),
      lastScanId: row.readNullable<String>('last_scan_id'),
      fileSize: row.readNullable<int>('file_size'),
      modifiedAt: row.readNullable<int>('modified_at'),
    );
  }


}
