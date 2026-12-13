import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:local_music_player/core/database/schema_v6_database.dart';

void main() {
  test('generated Drift v6 schema creates the approved SQLite structure', () async {
    final database = SchemaV6Database(NativeDatabase.memory());

    try {
      await database.customSelect('PRAGMA foreign_keys = ON').get();

      final tables = await database
          .customSelect("""
            SELECT name
            FROM sqlite_master
            WHERE type = 'table'
              AND name NOT LIKE 'sqlite_%'
          """)
          .get();

      final indexes = await database
          .customSelect("""
            SELECT name
            FROM sqlite_master
            WHERE type = 'index'
              AND name NOT LIKE 'sqlite_autoindex_%'
          """)
          .get();

      final foreignKeyViolations =
          await database.customSelect('PRAGMA foreign_key_check').get();

      final integrity = await database
          .customSelect('PRAGMA integrity_check')
          .get();

      expect(database.schemaVersion, 6);
      expect(tables, hasLength(34));
      expect(indexes, hasLength(45));
      expect(foreignKeyViolations, isEmpty);
      expect(integrity.single.data.values.single, 'ok');
    } finally {
      await database.close();
    }
  });
}
