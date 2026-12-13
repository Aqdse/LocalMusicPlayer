import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:local_music_player/core/database/schema_v6_database.dart';
import 'package:local_music_player/core/database/v6/drift_v6_audio_file_repository.dart';
import 'package:local_music_player/core/database/v6/v6_audio_files_dao.dart';

void main() {
  late SchemaV6Database database;
  late DriftV6AudioFileRepository repository;

  setUp(() async {
    database = SchemaV6Database(NativeDatabase.memory());
    await database.customStatement('PRAGMA foreign_keys = ON');
    repository = DriftV6AudioFileRepository(V6AudioFilesDao(database));
  });

  tearDown(() async {
    await database.close();
  });

  test('creates an independent AudioFile without a Track assignment', () async {
    await repository.createAudioFile(
      audioFileId: 'file-a',
      createdAt: 10,
      updatedAt: 11,
      fileSize: 4096,
      modifiedAt: 9,
      format: 'flac',
      codec: 'flac',
      durationMs: 180000,
      bitrate: 900000,
      sampleRate: 44100,
      totalSamples: 7938000,
      channels: 2,
      bitDepth: 24,
    );

    final row = await repository.getById('file-a');
    expect(row, isNotNull);
    expect(row!.audioFileId, 'file-a');
    expect(row.fileSize, 4096);
    expect(row.totalSamples, 7938000);
    expect(row.format, 'flac');
    expect(await repository.getById('missing'), isNull);
    expect((await repository.getAll()).map((e) => e.audioFileId), ['file-a']);

    final columns = await database.customSelect(
      'PRAGMA table_info(audio_files)',
    ).get();
    expect(
      columns.map((column) => column.read<String>('name')),
      isNot(contains('track_id')),
    );
  });

  test('updates technical properties and clears nullable values', () async {
    await repository.createAudioFile(
      audioFileId: 'file-a',
      createdAt: 10,
      updatedAt: 11,
      fileSize: 4096,
      modifiedAt: 9,
      format: 'flac',
      codec: 'flac',
      durationMs: 180000,
      bitrate: 900000,
      sampleRate: 44100,
      totalSamples: 7938000,
      channels: 2,
      bitDepth: 24,
    );

    expect(
      await repository.updateTechnicalProperties(
        audioFileId: 'file-a',
        fileSize: 2048,
        modifiedAt: 12,
        format: 'wav',
        codec: 'pcm',
        durationMs: 90000,
        bitrate: null,
        sampleRate: 48000,
        totalSamples: 4320000,
        channels: 2,
        bitDepth: 16,
        updatedAt: 13,
      ),
      isTrue,
    );
    expect(
      await repository.updateTechnicalProperties(
        audioFileId: 'missing',
        fileSize: null,
        modifiedAt: null,
        format: null,
        codec: null,
        durationMs: null,
        bitrate: null,
        sampleRate: null,
        totalSamples: null,
        channels: null,
        bitDepth: null,
        updatedAt: 14,
      ),
      isFalse,
    );

    final row = (await repository.getById('file-a'))!;
    expect(row.format, 'wav');
    expect(row.codec, 'pcm');
    expect(row.fileSize, 2048);
    expect(row.bitrate, isNull);
    expect(row.totalSamples, 4320000);
    expect(row.updatedAt, 13);
  });

  test('fingerprints are exact-match evidence and never merge AudioFiles',
      () async {
    for (final id in ['file-a', 'file-b']) {
      await repository.createAudioFile(
        audioFileId: id,
        createdAt: 10,
        updatedAt: 10,
      );
    }

    expect(
      await repository.setFingerprint(
        audioFileId: 'file-a',
        fingerprintValue: 'hash-1',
        fingerprintAlgorithm: 'fp-v1',
        fingerprintVersion: '1',
        fingerprintedAt: 20,
      ),
      isTrue,
    );
    expect(
      await repository.setFingerprint(
        audioFileId: 'missing',
        fingerprintValue: 'hash-1',
        fingerprintAlgorithm: 'fp-v1',
        fingerprintVersion: '1',
        fingerprintedAt: 20,
      ),
      isFalse,
    );

    final matches = await repository.findByFingerprint(
      fingerprintValue: 'hash-1',
      fingerprintAlgorithm: 'fp-v1',
      fingerprintVersion: '1',
    );
    expect(matches.map((row) => row.audioFileId), ['file-a']);
    expect(await repository.getAll(), hasLength(2));

    expect(await repository.clearFingerprint('file-a'), isTrue);
    expect(await repository.clearFingerprint('missing'), isFalse);
    expect(
      await repository.findByFingerprint(
        fingerprintValue: 'hash-1',
        fingerprintAlgorithm: 'fp-v1',
        fingerprintVersion: '1',
      ),
      isEmpty,
    );
    expect(await repository.getAll(), hasLength(2));
  });

  test('deletes only the database AudioFile record', () async {
    await repository.createAudioFile(
      audioFileId: 'file-a',
      createdAt: 10,
      updatedAt: 10,
    );

    expect(await repository.deleteAudioFile('file-a'), isTrue);
    expect(await repository.deleteAudioFile('file-a'), isFalse);
    expect(await repository.getAll(), isEmpty);
  });
}
