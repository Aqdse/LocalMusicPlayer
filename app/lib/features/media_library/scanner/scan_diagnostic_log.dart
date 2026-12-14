import 'dart:io';

import 'scan_progress.dart';
import 'scan_request.dart';

/// Writes compact diagnostic records to a dedicated Windows Desktop folder.
final class ScanDiagnosticLog {
  ScanDiagnosticLog._(this._writeContent, this.path);

  ScanDiagnosticLog.forTesting({
    required Future<void> Function(String content) writeContent,
  }) : _writeContent = writeContent,
       path = '<test>';

  final Future<void> Function(String content) _writeContent;
  final String path;
  final StringBuffer _pending = StringBuffer();
  Future<void> _writeQueue = Future<void>.value();
  int _pendingLines = 0;
  bool _disabled = false;
  final DateTime _startedAt = DateTime.now();
  int discovered = 0;
  int accepted = 0;
  int skipped = 0;
  int filteredOut = 0;
  int strategySkipped = 0;
  int checkpointSkipped = 0;
  int succeeded = 0;
  int unsupported = 0;
  int failedFiles = 0;
  int issues = 0;

  static Future<ScanDiagnosticLog> create({
    required String scanId,
    required String sourceId,
    required ScanMode mode,
  }) async {
    final desktop = await _desktopDirectory();
    final directory = Directory(
      '${desktop.path}${Platform.pathSeparator}LocalMusicPlayer'
      '${Platform.pathSeparator}ScanLogs',
    );
    await directory.create(recursive: true);
    final timestamp = DateTime.now().toLocal().toIso8601String()
        .replaceAll(':', '-').replaceAll('.', '-');
    final safeId = scanId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final file = File(
      '${directory.path}${Platform.pathSeparator}scan_${timestamp}_${safeId}.txt',
    );
    await file.create(exclusive: true);
    final log = ScanDiagnosticLog._(
      (content) async {
        await file.writeAsString(content, mode: FileMode.append, flush: true);
      },
      file.path,
    );
    await log.write(
      'LocalMusicPlayer scan diagnostics\n'
      'Started: ${DateTime.now().toIso8601String()}\n'
      'Scan ID: $scanId\nSource ID: $sourceId\nMode: ${mode.name}\n'
      'Format: one record per discovered file; paths are relative to Source '
      'when available.\n'
      '------------------------------------------------------------\n',
    );
    return log;
  }

  static Future<Directory> _desktopDirectory() async {
    final environment = Platform.environment;
    try {
      final result = await Process.run(
        'reg',
        <String>[
          'query',
          r'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders',
          '/v',
          'Desktop',
        ],
        runInShell: false,
      );
      if (result.exitCode == 0) {
        final match = RegExp(
          r'Desktop\s+REG_(?:EXPAND_)?SZ\s+(.+)$',
          multiLine: true,
          caseSensitive: false,
        ).firstMatch(result.stdout.toString());
        if (match != null) {
          var path = match.group(1)!.trim();
          path = path.replaceAllMapped(
            RegExp(r'%([^%]+)%'),
            (match) {
              final key = match.group(1)!.toLowerCase();
              for (final entry in environment.entries) {
                if (entry.key.toLowerCase() == key) return entry.value;
              }
              return match.group(0)!;
            },
          );
          final directory = Directory(path);
          if (directory.existsSync()) return directory;
        }
      }
    } catch (_) {
      // Fall back to common Desktop locations if registry lookup is blocked.
    }

    final profile = environment['USERPROFILE'];
    final candidates = <String>[
      if (environment['OneDriveCommercial']?.isNotEmpty ?? false)
        '${environment['OneDriveCommercial']}\\Desktop',
      if (environment['OneDriveConsumer']?.isNotEmpty ?? false)
        '${environment['OneDriveConsumer']}\\Desktop',
      if (environment['OneDrive']?.isNotEmpty ?? false)
        '${environment['OneDrive']}\\Desktop',
      if (profile?.isNotEmpty ?? false) '$profile\\Desktop',
    ];
    for (final candidate in candidates) {
      final directory = Directory(candidate);
      if (directory.existsSync()) return directory;
    }
    throw StateError('Windows Desktop directory could not be determined.');
  }
  Future<void> write(String message) async {
    if (_disabled) return;
    _pending.write(message);
    _pendingLines += '\n'.allMatches(message).length;
    if (_pendingLines >= 25) await flush();
  }

  Future<void> recordFile(
    String filePath, {
    required String status,
    required String details,
  }) async {
    discovered++;
    if (details.contains('FILTER=ACCEPT')) accepted++;
    switch (status) {
      case 'ACCEPT':
        break;
      case 'SKIP':
        skipped++;
        if (details.contains('REASON=UNSUPPORTED_EXTENSION')) {
          filteredOut++;
        } else {
          strategySkipped++;
        }
        break;
      case 'CHECKPOINT':
        skipped++;
        checkpointSkipped++;
        break;
      case 'OK':
        succeeded++;
        break;
      case 'UNSUPPORTED':
        unsupported++;
        break;
      case 'ERROR':
        failedFiles++;
        break;
    }
    final normalizedDetails = details.replaceAll(RegExp(r'[\r\n]+'), ' | ');
    final suffix = normalizedDetails.isEmpty ? '' : ' | $normalizedDetails';
    await write('[$status] $filePath$suffix\n');
  }

  Future<void> recordIssue(String details) async {
    issues++;
    final normalizedDetails = details.replaceAll(RegExp(r'[\r\n]+'), ' | ');
    await write('[ISSUE] $normalizedDetails\n');
  }

  Future<void> finish(
    ScanProgress progress, {
    required int uniqueTracksRegistered,
  }) async {
    await write(
      '\n==================== SUMMARY ====================\n'
      'Final status: ${progress.status.name}\n'
      'Discovered file entries: $discovered\n'
      'Accepted by extension filter: $accepted\n'
      'Skipped files: $skipped\n'
      'Filtered out by extension: $filteredOut\n'
      'Skipped by strategy: $strategySkipped\n'
      'Skipped by resume checkpoint: $checkpointSkipped\n'
      'Successfully registered/updated files: $succeeded\n'
      'Unique Track IDs successfully registered/updated in this ScanRun: $uniqueTracksRegistered\n'
      'Unsupported file contents: $unsupported\n'
      'Files with processing/registration errors: $failedFiles\n'
      'Additional scan issues: $issues\n'
      'Scanner counters: found=${progress.filesDiscovered}, '
      'new=${progress.filesNew}, changed=${progress.filesChanged}, '
      'error-events=${progress.errorCount}\n'
      'Duration ms: ${DateTime.now().difference(_startedAt).inMilliseconds}\n'
      'Finished: ${DateTime.now().toIso8601String()}\n',
    );
    await flush();
  }

  Future<void> flush() {
    if (_disabled || _pending.isEmpty) return _writeQueue;
    final content = _pending.toString();
    _pending.clear();
    _pendingLines = 0;
    _writeQueue = _writeQueue.then((_) async {
      if (_disabled) return;
      try {
        await _writeContent(content);
      } catch (_) {
        // Diagnostic I/O is observational and must never fail a ScanRun.
        _disabled = true;
        _pending.clear();
        _pendingLines = 0;
      }
    });
    return _writeQueue;
  }
}
