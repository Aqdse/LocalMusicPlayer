import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/features/media_library/scanner/scan_diagnostic_log.dart';
import 'package:local_music_player/features/media_library/scanner/scan_progress.dart';
import 'package:local_music_player/features/media_library/scanner/scan_request.dart';

void main() {
  const progress = ScanProgress(
    scanId: 'scan-1',
    sourceId: 'source-1',
    mode: ScanMode.full,
    status: ScanStatus.completed,
    filesDiscovered: 2,
    filesNew: 1,
    filesChanged: 0,
    errorCount: 0,
  );

  test('diagnostic write failures never escape and disable further writes', () async {
    var writeAttempts = 0;
    final log = ScanDiagnosticLog.forTesting(
      writeContent: (_) async {
        writeAttempts++;
        throw const FileSystemException('simulated disk failure');
      },
    );
    await log.recordFile('album/track.flac', status: 'OK', details: 'FILTER=ACCEPT; PROCESS=OK; REGISTER=SUCCESS');
    await expectLater(log.flush(), completes);
    await expectLater(log.recordIssue('FILE_METADATA reason=STORAGE_METADATA_UNAVAILABLE'), completes);
    await expectLater(log.finish(progress), completes);
    expect(writeAttempts, 1);
  });

  test('summary distinguishes extension, strategy and checkpoint skips', () async {
    final writes = <String>[];
    final log = ScanDiagnosticLog.forTesting(
      writeContent: (content) async => writes.add(content),
    );
    await log.recordFile('cover.jpg', status: 'SKIP', details: 'FILTER=REJECT; REASON=UNSUPPORTED_EXTENSION');
    await log.recordFile('known.flac', status: 'SKIP', details: 'FILTER=ACCEPT; PROCESS=SKIPPED_KNOWN_LIGHT');
    await log.recordFile('resumed.flac', status: 'CHECKPOINT', details: 'FILTER=ACCEPT; PROCESS=SKIPPED_UNCHANGED_RESUME_CHECKPOINT');
    await log.finish(progress);

    final summary = writes.join();
    expect(summary, contains('Skipped files: 2'));
    expect(summary, contains('Filtered out by extension: 1'));
    expect(summary, contains('Skipped by strategy: 1'));
    expect(summary, contains('Skipped by resume checkpoint: 1'));
    expect(summary, contains('Duration ms:'));
  });
}
