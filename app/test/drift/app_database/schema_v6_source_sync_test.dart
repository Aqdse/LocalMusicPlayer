import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _normalizeStatement(String statement) => statement
    .replaceAll('\uFEFF', '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim()
    .toLowerCase();

File _findFile(List<String> paths) {
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) return file;
  }
  throw StateError('Required schema source file was not found.');
}

List<String> _extract(String source, String pattern) => RegExp(
  pattern,
  caseSensitive: false,
).allMatches(source).map((match) => _normalizeStatement(match.group(0)!)).toList();

void main() {
  test('current runtime schema source is explicitly version 5', () {
    final schemaFile = _findFile([
      'lib/core/database/schema.drift',
      'app/lib/core/database/schema.drift',
    ]);
    final source = schemaFile.readAsStringSync();
    expect(source, contains('SQLite schema, version 5'));
    expect(
      RegExp(r'CREATE\s+TABLE\s+[A-Za-z0-9_]+', caseSensitive: false)
          .allMatches(source),
      hasLength(25),
    );
    expect(
      RegExp(r'CREATE\s+(?:UNIQUE\s+)?INDEX\s+[A-Za-z0-9_]+', caseSensitive: false)
          .allMatches(source),
      hasLength(33),
    );
  });

  test('v6 Drift schema source exactly matches approved target DDL', () {
    final driftFile = _findFile([
      'lib/core/database/schema_v6.drift',
      'app/lib/core/database/schema_v6.drift',
    ]);
    final targetFile = _findFile([
      '../docs/DECISIONS/SCHEMA_V6_TARGET_SCHEMA.sql',
      'docs/DECISIONS/SCHEMA_V6_TARGET_SCHEMA.sql',
    ]);

    final drift = driftFile.readAsStringSync();
    final target = targetFile.readAsStringSync();

    final driftTables = _extract(
      drift,
      r'CREATE\s+TABLE\s+[A-Za-z0-9_]+\s*\([\s\S]*?\);',
    );
    final targetTables = _extract(
      target,
      r'CREATE\s+TABLE\s+[A-Za-z0-9_]+\s*\([\s\S]*?\);',
    );
    final driftIndexes = _extract(
      drift,
      r'CREATE\s+(?:UNIQUE\s+)?INDEX\s+[A-Za-z0-9_]+\s+ON[\s\S]*?;',
    );
    final targetIndexes = _extract(
      target,
      r'CREATE\s+(?:UNIQUE\s+)?INDEX\s+[A-Za-z0-9_]+\s+ON[\s\S]*?;',
    );

    expect(driftTables, hasLength(34));
    expect(targetTables, hasLength(34));
    expect(driftIndexes, hasLength(45));
    expect(targetIndexes, hasLength(45));
    expect(driftTables.toSet(), hasLength(driftTables.length),
        reason: 'Drift table declarations must be unique');
    expect(driftIndexes.toSet(), hasLength(driftIndexes.length),
        reason: 'Drift index declarations must be unique');
    expect(driftTables.toSet(), equals(targetTables.toSet()),
        reason: 'Drift table definitions must match target DDL');
    expect(driftIndexes.toSet(), equals(targetIndexes.toSet()),
        reason: 'Drift index definitions must match target DDL');
  });
}
