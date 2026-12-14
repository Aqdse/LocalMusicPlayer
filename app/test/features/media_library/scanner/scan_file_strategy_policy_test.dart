import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/models/source_audio_file_scan_state_record.dart';
import 'package:local_music_player/core/storage/storage_file_entry.dart';
import 'package:local_music_player/core/storage/storage_resource_ref.dart';
import 'package:local_music_player/features/media_library/scanner/scan_file_strategy_policy.dart';
import 'package:local_music_player/features/media_library/scanner/scan_request.dart';

void main() {
  const policy = ScanFileStrategyPolicy();
  const entry = StorageFileEntry(
    resource: StorageFileRef(
      locator: r'C:\Music\song.mp3',
      normalizedLocator: r'c:\music\song.mp3',
    ),
    displayName: 'song.mp3',
    sizeBytes: 1200,
    modifiedAt: 500,
  );
  const known = SourceAudioFileScanStateRecord(
    sourceId: 'source-1',
    audioFileId: 'audio-1',
    locationId: 'location-1',
    lastScanId: 'older-scan',
    fileSize: 1200,
    modifiedAt: 500,
  );

  test('Light skips every known path regardless of signature changes', () {
    const changed = StorageFileEntry(
      resource: StorageFileRef(
        locator: r'C:\Music\song.mp3',
        normalizedLocator: r'c:\music\song.mp3',
      ),
      displayName: 'song.mp3',
      sizeBytes: 9999,
      modifiedAt: 900,
    );

    expect(
      policy.decide(mode: ScanMode.light, entry: changed, knownState: known),
      ScanFileDecision.skipKnownLight,
    );
  });

  test('Light processes a path not associated with this Source', () {
    expect(
      policy.decide(mode: ScanMode.light, entry: entry, knownState: null),
      ScanFileDecision.process,
    );
  });

  test('Incremental skips a known path with matching complete signature', () {
    expect(
      policy.decide(mode: ScanMode.incremental, entry: entry, knownState: known),
      ScanFileDecision.skipKnownUnchangedIncremental,
    );
  });

  test('Incremental retries a known path without a successful checkpoint', () {
    const failedPreviousAttempt = SourceAudioFileScanStateRecord(
      sourceId: 'source-1',
      audioFileId: 'audio-1',
      locationId: 'location-1',
      lastScanId: null,
      fileSize: 1200,
      modifiedAt: 500,
    );

    expect(
      policy.decide(
        mode: ScanMode.incremental,
        entry: entry,
        knownState: failedPreviousAttempt,
      ),
      ScanFileDecision.process,
    );
  });

  test('Incremental processes a known path when size or time changes', () {
    const changed = StorageFileEntry(
      resource: StorageFileRef(
        locator: r'C:\Music\song.mp3',
        normalizedLocator: r'c:\music\song.mp3',
      ),
      displayName: 'song.mp3',
      sizeBytes: 1201,
      modifiedAt: 500,
    );

    expect(
      policy.decide(
        mode: ScanMode.incremental,
        entry: changed,
        knownState: known,
      ),
      ScanFileDecision.process,
    );
  });

  test('Incremental processes a known path when either signature is unknown', () {
    const unknownCurrent = StorageFileEntry(
      resource: StorageFileRef(
        locator: r'C:\Music\song.mp3',
        normalizedLocator: r'c:\music\song.mp3',
      ),
      displayName: 'song.mp3',
      sizeBytes: 1200,
    );
    const unknownStored = SourceAudioFileScanStateRecord(
      sourceId: 'source-1',
      audioFileId: 'audio-1',
      locationId: 'location-1',
      lastScanId: 'older-scan',
      fileSize: 1200,
      modifiedAt: null,
    );

    expect(
      policy.decide(
        mode: ScanMode.incremental,
        entry: unknownCurrent,
        knownState: known,
      ),
      ScanFileDecision.process,
    );
    expect(
      policy.decide(
        mode: ScanMode.incremental,
        entry: entry,
        knownState: unknownStored,
      ),
      ScanFileDecision.process,
    );
  });

  test('Full always delegates processing unless same-run resume checkpoint applies', () {
    expect(
      policy.decide(mode: ScanMode.full, entry: entry, knownState: known),
      ScanFileDecision.process,
    );
  });
}
