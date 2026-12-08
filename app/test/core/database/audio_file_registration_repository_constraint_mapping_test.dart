import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException, SqlExtendedError;

import 'package:local_music_player/core/database/daos/audio_file_registration_dao.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/models/audio_file_registration_request.dart';
import 'package:local_music_player/core/database/models/audio_file_registration_result.dart';
import 'package:local_music_player/core/database/models/audio_file_technical_snapshot.dart';
import 'package:local_music_player/core/database/repositories/drift_audio_file_registration_repository.dart';

class _ThrowingAudioFileRegistrationDao extends AudioFileRegistrationDao {
  _ThrowingAudioFileRegistrationDao(
    super.attachedDatabase,
    this.exception,
  );

  final Object exception;

  @override
  Future<AudioFileRegistrationResult> registerFile(
    AudioFileRegistrationRequest request,
  ) async {
    throw exception;
  }
}

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_registration_constraint_test_',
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

  const request = AudioFileRegistrationRequest(
    audioFileId: 'audio-1',
    sourceId: 'source-1',
    scanId: 'scan-1',
    locationUri: 'file:///music/track.flac',
    normalizedUri: 'file:///music/track.flac',
    expectedCurrentLocationId: null,
    newLocationId: 'location-1',
    relativePath: 'track.flac',
    observedAt: 2500,
    updatedAt: 2600,
    technicalSnapshot: AudioFileTechnicalSnapshot(
      fileSize: 4096,
      modifiedAt: 2400,
      format: 'flac',
      codec: 'flac',
      durationMs: 180000,
      bitrate: 900000,
      sampleRate: 44100,
      channels: 2,
      bitDepth: 16,
    ),
    metadataSnapshot: null,
    processingCompleted: true,
  );

  test('maps Audio File primary key conflict', () async {
    final exception = SqliteException(
      extendedResultCode: SqlExtendedError.SQLITE_CONSTRAINT_PRIMARYKEY,
      message: 'PRIMARY KEY constraint failed: audio_files.audio_file_id',
    );

    final repository = DriftAudioFileRegistrationRepository(
      _ThrowingAudioFileRegistrationDao(database, exception),
    );

    final result = await repository.registerFile(request);

    expect(result, isA<AudioFileRegistrationConflict>());
    expect(
      (result as AudioFileRegistrationConflict).reason,
      AudioFileRegistrationConflictReason.audioFileIdCollision,
    );
  });

  test('maps Location primary key conflict', () async {
    final exception = SqliteException(
      extendedResultCode: SqlExtendedError.SQLITE_CONSTRAINT_PRIMARYKEY,
      message:
          'PRIMARY KEY constraint failed: audio_file_locations.location_id',
    );

    final repository = DriftAudioFileRegistrationRepository(
      _ThrowingAudioFileRegistrationDao(database, exception),
    );

    final result = await repository.registerFile(request);

    expect(result, isA<AudioFileRegistrationConflict>());
    expect(
      (result as AudioFileRegistrationConflict).reason,
      AudioFileRegistrationConflictReason.locationIdCollision,
    );
  });

  test('maps Source association composite primary key conflict', () async {
    final exception = SqliteException(
      extendedResultCode: SqlExtendedError.SQLITE_CONSTRAINT_PRIMARYKEY,
      message:
          'PRIMARY KEY constraint failed: source_audio_files.source_id, source_audio_files.location_id',
    );

    final repository = DriftAudioFileRegistrationRepository(
      _ThrowingAudioFileRegistrationDao(database, exception),
    );

    final result = await repository.registerFile(request);

    expect(result, isA<AudioFileRegistrationConflict>());
    expect(
      (result as AudioFileRegistrationConflict).reason,
      AudioFileRegistrationConflictReason.sourceAssociationMismatch,
    );
  });
}
