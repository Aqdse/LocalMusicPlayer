import 'package:drift/drift.dart';

import '../database.dart';
import '../models/source_audio_file_scan_state_record.dart';

class SourceAudioFilesDao extends DatabaseAccessor<AppDatabase> {
  SourceAudioFilesDao(super.attachedDatabase);

  /// Records that an Audio File Object was found in a source.
  ///
  /// The source and scan must exist. The scan must belong to the
  /// source and currently be running.
  ///
  /// If the association already exists, firstSeenAt is preserved.
  Future<int> recordSeen({
    required String sourceId,
    required String audioFileId,
    required String locationId,
    required int seenAt,
    required String scanId,
    String? relativePath,
  }) {
    return attachedDatabase.transaction(() async {
      final source =
          await (attachedDatabase.select(attachedDatabase.musicSources)..where(
                (item) =>
                    item.sourceId.equals(sourceId) & item.deletedAt.isNull(),
              ))
              .getSingleOrNull();

      if (source == null) {
        throw StateError('Active music source does not exist.');
      }

      if (source.accessStatus != 'available') {
        throw StateError(
          'Cannot record a file from a source that is not available.',
        );
      }

      final scan =
          await (attachedDatabase.select(
                attachedDatabase.sourceScanRuns,
              )..where(
                (item) =>
                    item.scanId.equals(scanId) & item.sourceId.equals(sourceId),
              ))
              .getSingleOrNull();

      if (scan == null) {
        throw StateError(
          'Scan does not exist or does not belong to this source.',
        );
      }

      if (scan.status != 'running') {
        throw StateError('Files can only be recorded during a running scan.');
      }

      final location =
          await (attachedDatabase.select(attachedDatabase.audioFileLocations)
                ..where(
                  (item) =>
                      item.locationId.equals(locationId) &
                      item.audioFileId.equals(audioFileId),
                ))
              .getSingleOrNull();

      if (location == null) {
        throw StateError(
          'The location does not belong to the specified Audio File Object.',
        );
      }

      if (location.isCurrent != 1) {
        throw StateError(
          'Historical locations cannot be recorded as currently present.',
        );
      }

      final existing =
          await (attachedDatabase.select(attachedDatabase.sourceAudioFiles)
                ..where(
                  (item) =>
                      item.sourceId.equals(sourceId) &
                      item.locationId.equals(locationId),
                ))
              .getSingleOrNull();

      if (existing == null) {
        return attachedDatabase
            .into(attachedDatabase.sourceAudioFiles)
            .insert(
              SourceAudioFilesCompanion.insert(
                sourceId: sourceId,
                audioFileId: audioFileId,
                locationId: locationId,
                relativePath: Value(relativePath),
                firstSeenAt: seenAt,
                lastSeenAt: seenAt,
                lastScanId: Value(scanId),
                presenceStatus: 'present',
              ),
            );
      }

      if (existing.audioFileId != audioFileId) {
        throw StateError(
          'The existing source association references another Audio File Object.',
        );
      }

      if (seenAt < existing.lastSeenAt) {
        throw ArgumentError.value(
          seenAt,
          'seenAt',
          'Observation time cannot be earlier than the previous observation.',
        );
      }

      return (attachedDatabase.update(attachedDatabase.sourceAudioFiles)..where(
            (item) =>
                item.sourceId.equals(sourceId) &
                item.locationId.equals(locationId),
          ))
          .write(
            SourceAudioFilesCompanion(
              relativePath: Value(relativePath),
              lastSeenAt: Value(seenAt),
              lastScanId: Value(scanId),
              presenceStatus: const Value('present'),
            ),
          );
    });
  }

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

  /// Marks associations as not seen after a successful full scan.
  ///
  /// The source must still exist, must not be soft-deleted,
  /// and must be available.
  ///
  /// The scan must belong to the source, be a completed full scan,
  /// and have no recorded errors.
  ///
  /// Associations observed during this scan remain present.
  /// Other associations retain their last observation timestamps.
  Future<int> markNotSeenAfterSuccessfulFullScan({
    required String sourceId,
    required String scanId,
  }) {
    return attachedDatabase.transaction(() async {
      final source =
          await (attachedDatabase.select(attachedDatabase.musicSources)..where(
                (item) =>
                    item.sourceId.equals(sourceId) & item.deletedAt.isNull(),
              ))
              .getSingleOrNull();

      if (source == null) {
        throw StateError(
          'Cannot update file presence for a missing or deleted source.',
        );
      }

      if (source.accessStatus != 'available') {
        throw StateError(
          'Cannot update file presence for a source that is not available.',
        );
      }

      final scan =
          await (attachedDatabase.select(
                attachedDatabase.sourceScanRuns,
              )..where(
                (item) =>
                    item.scanId.equals(scanId) & item.sourceId.equals(sourceId),
              ))
              .getSingleOrNull();

      if (scan == null) {
        throw StateError(
          'Scan does not exist or does not belong to this source.',
        );
      }

      if (scan.scanType != 'full' ||
          scan.status != 'completed' ||
          scan.errorCount != 0) {
        throw StateError(
          'Only a completed full scan without errors can mark files as not seen.',
        );
      }

      return attachedDatabase.customUpdate(
        'UPDATE source_audio_files '
        'SET presence_status = ? '
        'WHERE source_id = ? '
        'AND (last_scan_id IS NULL OR last_scan_id <> ?)',
        variables: [
          const Variable<String>('not_seen'),
          Variable<String>(sourceId),
          Variable<String>(scanId),
        ],
        updates: {attachedDatabase.sourceAudioFiles},
      );
    });
  }
}
