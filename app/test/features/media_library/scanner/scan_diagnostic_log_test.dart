import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/features/media_library/scanner/scan_diagnostic_log.dart';
import 'package:local_music_player/features/media_library/scanner/scan_progress.dart';
import 'package:local_music_player/features/media_library/scanner/scan_request.dart';

void main() {
  test('summary distinguishes registered files from unique Track IDs', () async {
    final writes = <String>[];
    final log = ScanDiagnosticLog.forTesting(
      writeContent: (content) async => writes.add(content),
    );

    await log.recordFile(
      'one.flac',
      status: 'OK',
      details: 'FILTER=ACCEPT; REGISTER=SUCCESS',
    );
    await log.recordFile(
      'two.flac',
      status: 'OK',
      details: 'FILTER=ACCEPT; REGISTER=SUCCESS',
    );

    await log.finish(
      const ScanProgress(
        scanId: 'scan-1',
        sourceId: 'source-1',
        mode: ScanMode.full,
        status: ScanStatus.completed,
        filesDiscovered: 4,
        filesNew: 3,
        filesChanged: 1,
        errorCount: 0,
      ),
      uniqueTracksRegistered: 1,
    );

    final summary = writes.join();
    expect(summary, contains('Successfully registered/updated files: 2'));
    expect(summary, contains('Unique Track IDs successfully registered/updated in this ScanRun: 1'));
    expect(summary, contains('Scanner counters: found=4, new=3, changed=1'));
  });
}
