import 'dart:convert';

import 'package:drift/drift.dart';

import '../database.dart';

class SettingsDao extends DatabaseAccessor<AppDatabase> {
  SettingsDao(super.attachedDatabase);

  /// Inserts or updates a setting.
  ///
  /// [valueJson] must contain valid JSON.
  /// The DAO does not interpret the JSON structure or apply defaults.
  ///
  /// The operation is atomic and updates the existing row when [key]
  /// already exists.
  Future<int> setValue({
    required String key,
    required String valueJson,
    required int updatedAt,
  }) async {
    if (key.trim().isEmpty) {
      throw ArgumentError.value(key, 'key', 'Must not be empty.');
    }

    jsonDecode(valueJson);

    return attachedDatabase.customInsert(
      '''
      INSERT INTO settings ("key", value_json, updated_at)
      VALUES (?, ?, ?)
      ON CONFLICT("key") DO UPDATE SET
        value_json = excluded.value_json,
        updated_at = excluded.updated_at
      ''',
      variables: [
        Variable<String>(key),
        Variable<String>(valueJson),
        Variable<int>(updatedAt),
      ],
      updates: {attachedDatabase.settings},
    );
  }

  /// Returns a setting by its key,
  /// or null if it does not exist.
  Future<Setting?> getByKey(String key) {
    return (attachedDatabase.select(
      attachedDatabase.settings,
    )..where((setting) => setting.key.equals(key))).getSingleOrNull();
  }

  /// Returns all settings ordered by key.
  Future<List<Setting>> getAll() {
    return (attachedDatabase.select(
      attachedDatabase.settings,
    )..orderBy([(setting) => OrderingTerm.asc(setting.key)])).get();
  }

  /// Deletes a setting by its key.
  ///
  /// Returns 0 if the setting does not exist.
  Future<int> deleteByKey(String key) {
    return (attachedDatabase.delete(
      attachedDatabase.settings,
    )..where((setting) => setting.key.equals(key))).go();
  }
}
