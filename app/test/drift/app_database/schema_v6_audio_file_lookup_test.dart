import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/schema_v6_database.dart';
import 'package:local_music_player/core/database/v6/drift_v6_audio_file_lookup_repository.dart';
import 'package:local_music_player/core/database/v6/v6_audio_file_lookup_dao.dart';

void main() {
  late SchemaV6Database database;
  late DriftV6AudioFileLookupRepository repository;

  setUp(() async {
    database = SchemaV6Database(NativeDatabase.memory());
    repository = DriftV6AudioFileLookupRepository(
      V6AudioFileLookupDao(database),
    );

    await database.customStatement('''
      INSERT INTO music_sources (
        source_id, source_uri, normalized_source_uri, display_name,
        source_type, access_status, added_at
      ) VALUES (
        'source-a', 'file:///music', 'file:///music', 'Music',
        'folder', 'available', 1
      )
    ''');
    await database.customStatement('''
      INSERT INTO audio_files (audio_file_id, created_at, updated_at)
      VALUES ('audio-a', 2, 2)
    ''');
    await database.customStatement('''
      INSERT INTO audio_file_locations (
        location_id, audio_file_id, location_uri, normalized_uri,
        is_current, valid_from
      ) VALUES (
        'location-a', 'audio-a', 'file:///music/a.flac',
        'file:///music/a.flac', 1, 3
      )
    ''');
    await database.customStatement('''
      INSERT INTO source_audio_files (
        source_id, audio_file_id, location_id, first_seen_at,
        last_seen_at, last_scan_id, presence_status
      ) VALUES (
        'source-a', 'audio-a', 'location-a', 3, 4, NULL, 'present'
      )
    ''');
    await database.customStatement('''
      INSERT INTO tracks (track_id, created_at, updated_at)
      VALUES ('track-a', 5, 5)
    ''');
    await database.customStatement('''
      INSERT INTO track_audio_file_segments (
        segment_id, track_id, audio_file_id, created_at
      ) VALUES ('segment-a', 'track-a', 'audio-a', 6)
    ''');
  });

  tearDown(() async => database.close());

  test('resolves a current location only within the requested Source', () async {
    final found = await repository.findCurrentForSourceLocation(
      sourceId: 'source-a',
      normalizedUri: 'file:///music/a.flac',
    );

    expect(found, isNotNull);
    expect(found!.audioFileId, 'audio-a');
    expect(found.locationId, 'location-a');
    expect(found.locationUri, 'file:///music/a.flac');
    expect(found.normalizedUri, 'file:///music/a.flac');
    expect(found.presenceStatus, 'present');

    final otherSource = await repository.findCurrentForSourceLocation(
      sourceId: 'source-b',
      normalizedUri: 'file:///music/a.flac',
    );
    expect(otherSource, isNull);
  });

  test('resolves a current physical location across Sources', () async {
    await database.customStatement("""
      INSERT INTO music_sources (
        source_id, source_uri, normalized_source_uri, display_name,
        source_type, access_status, added_at
      ) VALUES (
        'source-b', 'file:///', 'file:///', 'Second Source',
        'folder', 'available', 7
      )
    """);

    await database.customStatement("""
      INSERT INTO source_audio_files (
        source_id, audio_file_id, location_id, first_seen_at,
        last_seen_at, last_scan_id, presence_status
      ) VALUES (
        'source-b', 'audio-a', 'location-a', 8, 9, NULL, 'present'
      )
    """);

    final found = await repository.findCurrentByNormalizedUri(
      'file:///music/a.flac',
    );

    expect(found, isNotNull);
    expect(found!.audioFileId, 'audio-a');
    expect(found.locationId, 'location-a');
    expect(found.normalizedUri, 'file:///music/a.flac');

    final secondSource = await repository.findCurrentForSourceLocation(
      sourceId: 'source-b',
      normalizedUri: 'file:///music/a.flac',
    );
    expect(secondSource, isNotNull);
    expect(secondSource!.audioFileId, 'audio-a');
  });

  test('returns active whole-file segments without inventing Track ownership',
      () async {
    final segments = await repository.getActiveSegmentsForAudioFile('audio-a');

    expect(segments, hasLength(1));
    expect(segments.single.audioFileId, 'audio-a');
    expect(segments.single.trackId, 'track-a');
    expect(segments.single.segmentId, 'segment-a');
    expect(segments.single.isWholeFile, isTrue);
    expect(segments.single.isCueSegment, isFalse);
  });

  test('returns no segment for an unassigned physical AudioFile', () async {
    await database.customStatement('''
      INSERT INTO audio_files (audio_file_id, created_at, updated_at)
      VALUES ('audio-unassigned', 7, 7)
    ''');

    expect(
      await repository.getActiveSegmentsForAudioFile('audio-unassigned'),
      isEmpty,
    );
  });
}
