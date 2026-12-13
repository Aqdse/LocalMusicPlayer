import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/schema_v6_triggers.dart';

String _normalizeSql(String sql) =>
    sql.replaceAll(RegExp(r'\s+'), ' ').trim().toLowerCase();

void main() {
  test('Dart schema v6 triggers exactly match the SQL source of truth', () {
    final candidates = [
      File('../docs/DECISIONS/SCHEMA_V6_SQL_TRIGGERS.sql'),
      File('docs/DECISIONS/SCHEMA_V6_SQL_TRIGGERS.sql'),
    ];
    final sourceFile = candidates.firstWhere(
      (file) => file.existsSync(),
      orElse: () => throw StateError(
        'Cannot locate docs/DECISIONS/SCHEMA_V6_SQL_TRIGGERS.sql '
        'from the current working directory',
      ),
    );
    final source = sourceFile.readAsStringSync();
    final sqlTriggers = RegExp(
      r'CREATE\s+TRIGGER\s+[A-Za-z0-9_]+[\s\S]*?^END\s*;',
      caseSensitive: false,
      multiLine: true,
    ).allMatches(source).map((match) => match.group(0)!).toList();

    final dartTriggers = schemaV6TriggerStatements;
    final sqlNames = sqlTriggers
        .map((sql) => RegExp(r'CREATE\s+TRIGGER\s+([A-Za-z0-9_]+)', caseSensitive: false)
            .firstMatch(sql)!.group(1)!.toLowerCase())
        .toList();
    final dartNames = dartTriggers
        .map((sql) => RegExp(r'CREATE\s+TRIGGER\s+([A-Za-z0-9_]+)', caseSensitive: false)
            .firstMatch(sql)!.group(1)!.toLowerCase())
        .toList();

    expect(sqlTriggers, hasLength(59));
    expect(dartTriggers, hasLength(sqlTriggers.length));
    expect(sqlNames.toSet(), hasLength(sqlNames.length),
        reason: 'SQL trigger names must be unique');
    expect(dartNames.toSet(), hasLength(dartNames.length),
        reason: 'Dart trigger names must be unique');
    expect(dartNames.toSet(), equals(sqlNames.toSet()));

    final normalizedSql = sqlTriggers.map(_normalizeSql).toSet();
    final normalizedDart = dartTriggers.map(_normalizeSql).toSet();
    expect(normalizedDart, equals(normalizedSql),
        reason: 'Dart trigger definitions must match SQL exactly');

    expect(dartNames, containsAll([
      'cue_sheet_revisions_status_insert_guard',
      'source_cue_sheets_identity_immutable',
      'source_cue_sheet_file_resolutions_external_only_update',
    ]));
    expect(dartNames,
        isNot(contains('active_cue_sheet_audio_files_validate_update')));
  });
}
