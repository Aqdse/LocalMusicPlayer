import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_settings_dao_test_',
    );

    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );

    await database.customSelect('SELECT 1').get();
  });

  tearDown(() async {
    await database.close();

    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  test('creates a setting', () async {
    final affectedRows = await database.settingsDao.setValue(
      key: 'theme',
      valueJson: '"dark"',
      updatedAt: 1000,
    );

    final setting = await database.settingsDao.getByKey('theme');

    expect(affectedRows, 1);
    expect(setting, isNotNull);
    expect(setting!.key, 'theme');
    expect(setting.valueJson, '"dark"');
    expect(setting.updatedAt, 1000);
  });

  test('updates an existing setting without creating a duplicate', () async {
    await database.settingsDao.setValue(
      key: 'theme',
      valueJson: '"light"',
      updatedAt: 1000,
    );

    await database.settingsDao.setValue(
      key: 'theme',
      valueJson: '"dark"',
      updatedAt: 2000,
    );

    final settings = await database.settingsDao.getAll();
    final setting = await database.settingsDao.getByKey('theme');

    expect(settings, hasLength(1));
    expect(setting, isNotNull);
    expect(setting!.valueJson, '"dark"');
    expect(setting.updatedAt, 2000);
  });

  test('accepts different valid JSON values', () async {
    final values = <String, String>{
      'object': '{"enabled":true}',
      'array': '[1,2,3]',
      'string': '"hello"',
      'number': '42',
      'boolean': 'true',
      'null': 'null',
    };

    for (final entry in values.entries) {
      await database.settingsDao.setValue(
        key: entry.key,
        valueJson: entry.value,
        updatedAt: 1000,
      );
    }

    final settings = await database.settingsDao.getAll();

    expect(settings, hasLength(values.length));

    for (final setting in settings) {
      expect(setting.valueJson, values[setting.key]);
    }
  });

  test('returns null when a setting does not exist', () async {
    final setting = await database.settingsDao.getByKey('missing');

    expect(setting, isNull);
  });

  test('returns all settings ordered by key', () async {
    await database.settingsDao.setValue(
      key: 'volume',
      valueJson: '0.5',
      updatedAt: 1000,
    );

    await database.settingsDao.setValue(
      key: 'theme',
      valueJson: '"dark"',
      updatedAt: 1000,
    );

    await database.settingsDao.setValue(
      key: 'language',
      valueJson: '"en"',
      updatedAt: 1000,
    );

    final settings = await database.settingsDao.getAll();

    expect(settings.map((setting) => setting.key).toList(), [
      'language',
      'theme',
      'volume',
    ]);
  });

  test('deletes only the setting with the specified key', () async {
    await database.settingsDao.setValue(
      key: 'theme',
      valueJson: '"dark"',
      updatedAt: 1000,
    );

    await database.settingsDao.setValue(
      key: 'volume',
      valueJson: '0.5',
      updatedAt: 1000,
    );

    final deletedCount = await database.settingsDao.deleteByKey('theme');

    final deletedSetting = await database.settingsDao.getByKey('theme');
    final remainingSetting = await database.settingsDao.getByKey('volume');

    expect(deletedCount, 1);
    expect(deletedSetting, isNull);
    expect(remainingSetting, isNotNull);
  });

  test('returns zero when deleting a non-existing setting', () async {
    final deletedCount = await database.settingsDao.deleteByKey('missing');

    expect(deletedCount, 0);
  });

  test('rejects an empty key', () async {
    await expectLater(
      database.settingsDao.setValue(
        key: '',
        valueJson: '"dark"',
        updatedAt: 1000,
      ),
      throwsArgumentError,
    );

    expect(await database.settingsDao.getAll(), isEmpty);
  });

  test('rejects a whitespace-only key', () async {
    await expectLater(
      database.settingsDao.setValue(
        key: '   ',
        valueJson: '"dark"',
        updatedAt: 1000,
      ),
      throwsArgumentError,
    );

    expect(await database.settingsDao.getAll(), isEmpty);
  });

  test('rejects invalid JSON', () async {
    await expectLater(
      database.settingsDao.setValue(
        key: 'theme',
        valueJson: '{"enabled":',
        updatedAt: 1000,
      ),
      throwsFormatException,
    );

    expect(await database.settingsDao.getAll(), isEmpty);
  });
}
