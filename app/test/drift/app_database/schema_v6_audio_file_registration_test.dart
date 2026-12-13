import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:local_music_player/core/database/models/v6_audio_file_registration.dart';
import 'package:local_music_player/core/database/schema_v6_database.dart';
import 'package:local_music_player/core/database/v6/drift_v6_audio_file_registration_repository.dart';
import 'package:local_music_player/core/database/v6/v6_audio_file_registration_dao.dart';

void main() {
  late SchemaV6Database db;
  late DriftV6AudioFileRegistrationRepository repository;

  setUp(() async {
    db = SchemaV6Database(NativeDatabase.memory());
    repository = DriftV6AudioFileRegistrationRepository(
      V6AudioFileRegistrationDao(db),
    );
    await db.customStatement("""
      INSERT INTO music_sources (
        source_id, source_uri, normalized_source_uri, display_name,
        source_type, access_status, is_enabled, added_at
      ) VALUES ('source-1', 'file:///music', 'file:///music', 'Music',
        'folder', 'available', 1, 1000)
    """);
    await db.customStatement("""
      INSERT INTO source_scan_runs (
        scan_id, source_id, scan_type, status, started_at, updated_at
      ) VALUES ('scan-1', 'source-1', 'full', 'running', 2000, 2000)
    """);
  });

  tearDown(() => db.close());

  V6AudioFileRegistrationRequest request({
    String audioFileId = 'audio-1',
    String locationUri = 'file:///music/a.flac',
    String normalizedUri = 'file:///music/a.flac',
    String? expectedLocationId,
    String? newLocationId = 'location-1',
    int observedAt = 3000,
    bool completed = true,
    V6AudioFileMetadataSnapshot? metadata,
    V6TrackSegmentAssignment? trackAssignment,
  }) => V6AudioFileRegistrationRequest(
    audioFileId: audioFileId,
    sourceId: 'source-1',
    scanId: 'scan-1',
    locationUri: locationUri,
    normalizedUri: normalizedUri,
    expectedCurrentLocationId: expectedLocationId,
    newLocationId: newLocationId,
    relativePath: 'a.flac',
    observedAt: observedAt,
    updatedAt: observedAt + 10,
    technical: const V6AudioFileTechnicalSnapshot(
      fileSize: 4096,
      modifiedAt: 2500,
      format: 'flac',
      codec: 'flac',
      durationMs: 180000,
      bitrate: 900000,
      sampleRate: 44100,
      totalSamples: 7938000,
      channels: 2,
      bitDepth: 24,
    ),
    metadata: metadata,
    trackAssignment: trackAssignment,
    processingCompleted: completed,
  );

  test('registers physical AudioFile, Location and Source checkpoint atomically', () async {
    final result = await repository.registerFile(request(
      metadata: const V6AudioFileMetadataSnapshot(
        title: 'Title', artist: 'Artist', album: 'Album',
        trackNumber: 1, trackTotal: 10, year: 2025,
        extraMetadataJson: null, readAt: 3000,
      ),
    ));
    expect(result, isA<V6AudioFileRegistrationSuccess>());
    final success = result as V6AudioFileRegistrationSuccess;
    expect(success.audioFileCreated, isTrue);
    expect(success.locationAction, V6AudioFileLocationAction.created);
    expect(success.checkpointRecorded, isTrue);

    final audio = await db.customSelect(
      "SELECT audio_file_id, total_samples FROM audio_files"
    ).getSingle();
    expect(audio.read<String>('audio_file_id'), 'audio-1');
    expect(audio.read<int>('total_samples'), 7938000);
    final association = await db.customSelect(
      "SELECT last_scan_id, presence_status FROM source_audio_files"
    ).getSingle();
    expect(association.read<String>('last_scan_id'), 'scan-1');
    expect(association.read<String>('presence_status'), 'present');
    final meta = await db.customSelect(
      "SELECT title FROM audio_file_metadata WHERE audio_file_id='audio-1'"
    ).getSingle();
    expect(meta.read<String>('title'), 'Title');
  });

  test('reuses same Location and moves while preserving history', () async {
    await repository.registerFile(request());
    final reused = await repository.registerFile(request(
      expectedLocationId: 'location-1',
      newLocationId: null,
      observedAt: 3100,
    ));
    expect((reused as V6AudioFileRegistrationSuccess).locationAction,
      V6AudioFileLocationAction.reused);

    final moved = await repository.registerFile(request(
      locationUri: 'file:///music/renamed.flac',
      normalizedUri: 'file:///music/renamed.flac',
      expectedLocationId: 'location-1',
      newLocationId: 'location-2',
      observedAt: 3200,
    ));
    expect((moved as V6AudioFileRegistrationSuccess).locationAction,
      V6AudioFileLocationAction.moved);
    final rows = await db.customSelect(
      "SELECT location_id, is_current FROM audio_file_locations ORDER BY valid_from"
    ).get();
    expect(rows, hasLength(2));
    expect(rows[0].read<int>('is_current'), 0);
    expect(rows[1].read<String>('location_id'), 'location-2');
    expect(rows[1].read<int>('is_current'), 1);
  });

  test('rejects non-running scan without writing', () async {
    await db.customStatement(
      "UPDATE source_scan_runs SET status='paused' WHERE scan_id='scan-1'"
    );
    final result = await repository.registerFile(request());
    expect(result, isA<V6AudioFileRegistrationRejected>());
    expect((result as V6AudioFileRegistrationRejected).reason,
      V6AudioFileRegistrationRejectionReason.scanNotRunning);
    expect(await db.customSelect('SELECT * FROM audio_files').get(), isEmpty);
  });

  test('incomplete processing clears checkpoint and increments scan errors', () async {
    await repository.registerFile(request());
    final result = await repository.registerFile(request(
      expectedLocationId: 'location-1',
      newLocationId: null,
      observedAt: 3100,
      completed: false,
    ));
    expect(result, isA<V6AudioFileRegistrationSuccess>());
    final association = await db.customSelect(
      'SELECT last_scan_id FROM source_audio_files'
    ).getSingle();
    expect(association.data['last_scan_id'], isNull);
    final scan = await db.customSelect(
      'SELECT error_count FROM source_scan_runs'
    ).getSingle();
    expect(scan.read<int>('error_count'), 1);
  });

  test('metadata persistence failure rolls back AudioFile, Location and association', () async {
    await db.customStatement("""
      CREATE TRIGGER reject_v6_metadata
      BEFORE INSERT ON audio_file_metadata
      BEGIN SELECT RAISE(ABORT, 'forced failure'); END
    """);
    final result = await repository.registerFile(request(
      metadata: const V6AudioFileMetadataSnapshot(
        title: 'Failure', artist: null, album: null,
        trackNumber: null, trackTotal: null, year: null,
        extraMetadataJson: null, readAt: 3000,
      ),
    ));
    expect(result, isA<V6AudioFileRegistrationFailure>());
    expect(await db.customSelect('SELECT * FROM audio_files').get(), isEmpty);
    expect(await db.customSelect('SELECT * FROM audio_file_locations').get(), isEmpty);
    expect(await db.customSelect('SELECT * FROM source_audio_files').get(), isEmpty);
  });
  test('creates Track and whole-file Segment in the same registration transaction', () async {
    final result = await repository.registerFile(request(
      trackAssignment: const V6TrackSegmentAssignment(
        trackId: 'track-1', segmentId: 'segment-1', createTrack: true,
      ),
    ));
    expect(result, isA<V6AudioFileRegistrationSuccess>());
    final success = result as V6AudioFileRegistrationSuccess;
    expect(success.trackId, 'track-1');
    expect(success.segmentId, 'segment-1');
    expect(success.segmentCreated, isTrue);
    expect(await db.customSelect('SELECT * FROM tracks').get(), hasLength(1));
    final segment = await db.customSelect(
      'SELECT track_id, audio_file_id, cue_sheet_track_id, start_sample, end_sample FROM track_audio_file_segments',
    ).getSingle();
    expect(segment.read<String>('track_id'), 'track-1');
    expect(segment.read<String>('audio_file_id'), 'audio-1');
    expect(segment.data['cue_sheet_track_id'], isNull);
    expect(segment.data['start_sample'], isNull);
    expect(segment.data['end_sample'], isNull);

    final repeated = await repository.registerFile(request(
      expectedLocationId: 'location-1', newLocationId: null, observedAt: 3100,
      trackAssignment: const V6TrackSegmentAssignment(
        trackId: 'track-1', segmentId: 'unused-segment-id', createTrack: false,
      ),
    ));
    final repeatedSuccess = repeated as V6AudioFileRegistrationSuccess;
    expect(repeatedSuccess.segmentCreated, isFalse);
    expect(repeatedSuccess.segmentId, 'segment-1');
    expect(await db.customSelect('SELECT * FROM track_audio_file_segments').get(), hasLength(1));
  });

  test('rolls back Track and Segment when a later write fails', () async {
    await db.customStatement("""
      CREATE TRIGGER reject_v6_metadata_after_segment
      BEFORE INSERT ON audio_file_metadata
      BEGIN SELECT RAISE(ABORT, 'forced failure'); END
    """);
    final result = await repository.registerFile(request(
      metadata: const V6AudioFileMetadataSnapshot(
        title: 'Failure', artist: null, album: null, trackNumber: null,
        trackTotal: null, year: null, extraMetadataJson: null, readAt: 3000,
      ),
      trackAssignment: const V6TrackSegmentAssignment(
        trackId: 'track-rollback', segmentId: 'segment-rollback', createTrack: true,
      ),
    ));
    expect(result, isA<V6AudioFileRegistrationFailure>());
    expect(await db.customSelect('SELECT * FROM audio_files').get(), isEmpty);
    expect(await db.customSelect('SELECT * FROM tracks').get(), isEmpty);
    expect(await db.customSelect('SELECT * FROM track_audio_file_segments').get(), isEmpty);
    expect(await db.customSelect('SELECT * FROM audio_file_locations').get(), isEmpty);
  });

}
