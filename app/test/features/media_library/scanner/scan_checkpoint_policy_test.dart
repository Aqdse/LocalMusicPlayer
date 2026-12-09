import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/models/source_audio_file_scan_state_record.dart';
import 'package:local_music_player/core/storage/storage_file_entry.dart';
import 'package:local_music_player/core/storage/storage_resource_ref.dart';
import 'package:local_music_player/features/media_library/scanner/scan_checkpoint_policy.dart';

void main() {
  group('ScanCheckpointPolicy', () {
    const policy = ScanCheckpointPolicy();

    const entry = StorageFileEntry(
      resource: StorageFileRef(
        locator: 'C:/Music/track.flac',
        normalizedLocator: 'c:/music/track.flac',
      ),
      displayName: 'track.flac',
      sizeBytes: 1024,
      modifiedAt: 2000,
    );

    const matchingCheckpoint = SourceAudioFileScanStateRecord(
      sourceId: 'source-1',
      audioFileId: 'audio-1',
      locationId: 'location-1',
      lastScanId: 'scan-1',
      fileSize: 1024,
      modifiedAt: 2000,
    );

    test('skips a file with a complete unchanged checkpoint in the same run', () {
      expect(
        policy.shouldSkip(
          scanId: 'scan-1',
          entry: entry,
          checkpoint: matchingCheckpoint,
        ),
        isTrue,
      );
    });

    test('does not skip when there is no persisted checkpoint', () {
      expect(
        policy.shouldSkip(scanId: 'scan-1', entry: entry, checkpoint: null),
        isFalse,
      );
    });

    test('does not reuse a checkpoint from another ScanRun', () {
      expect(
        policy.shouldSkip(
          scanId: 'scan-2',
          entry: entry,
          checkpoint: matchingCheckpoint,
        ),
        isFalse,
      );
    });

    test('reprocesses when the file size changes', () {
      final changed = StorageFileEntry(
        resource: entry.resource,
        displayName: entry.displayName,
        sizeBytes: 2048,
        modifiedAt: 2000,
      );

      expect(
        policy.shouldSkip(
          scanId: 'scan-1',
          entry: changed,
          checkpoint: matchingCheckpoint,
        ),
        isFalse,
      );
    });

    test('reprocesses when the modification time changes', () {
      final changed = StorageFileEntry(
        resource: entry.resource,
        displayName: entry.displayName,
        sizeBytes: 1024,
        modifiedAt: 3000,
      );

      expect(
        policy.shouldSkip(
          scanId: 'scan-1',
          entry: changed,
          checkpoint: matchingCheckpoint,
        ),
        isFalse,
      );
    });

    test('reprocesses when the current size is unavailable', () {
      final incomplete = StorageFileEntry(
        resource: entry.resource,
        displayName: entry.displayName,
        modifiedAt: 2000,
      );

      expect(
        policy.shouldSkip(
          scanId: 'scan-1',
          entry: incomplete,
          checkpoint: matchingCheckpoint,
        ),
        isFalse,
      );
    });

    test('reprocesses when the current modification time is unavailable', () {
      final incomplete = StorageFileEntry(
        resource: entry.resource,
        displayName: entry.displayName,
        sizeBytes: 1024,
      );

      expect(
        policy.shouldSkip(
          scanId: 'scan-1',
          entry: incomplete,
          checkpoint: matchingCheckpoint,
        ),
        isFalse,
      );
    });

    test('reprocesses when a persisted signature field is unavailable', () {
      const missingSize = SourceAudioFileScanStateRecord(
        sourceId: 'source-1',
        audioFileId: 'audio-1',
        locationId: 'location-1',
        lastScanId: 'scan-1',
        fileSize: null,
        modifiedAt: 2000,
      );
      const missingModifiedAt = SourceAudioFileScanStateRecord(
        sourceId: 'source-1',
        audioFileId: 'audio-1',
        locationId: 'location-1',
        lastScanId: 'scan-1',
        fileSize: 1024,
        modifiedAt: null,
      );

      expect(
        policy.shouldSkip(
          scanId: 'scan-1',
          entry: entry,
          checkpoint: missingSize,
        ),
        isFalse,
      );
      expect(
        policy.shouldSkip(
          scanId: 'scan-1',
          entry: entry,
          checkpoint: missingModifiedAt,
        ),
        isFalse,
      );
    });
  });
}
