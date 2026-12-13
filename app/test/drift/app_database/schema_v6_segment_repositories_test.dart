import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:local_music_player/core/database/schema_v6_database.dart';
import 'package:local_music_player/core/database/v6/drift_track_audio_file_segment_repository.dart';
import 'package:local_music_player/core/database/v6/drift_track_segment_preference_repository.dart';
import 'package:local_music_player/core/database/v6/track_audio_file_segments_dao.dart';
import 'package:local_music_player/core/database/v6/track_segment_preferences_dao.dart';

void main() {
  late SchemaV6Database database;
  late DriftTrackAudioFileSegmentRepository segments;
  late DriftTrackSegmentPreferenceRepository preferences;

  setUp(() async {
    database = SchemaV6Database(NativeDatabase.memory());
    await database.customStatement('PRAGMA foreign_keys = ON');

    await database.customStatement('''
      INSERT INTO tracks (track_id, created_at, updated_at)
      VALUES ('track-a', 1, 1), ('track-b', 1, 1)
    ''');
    await database.customStatement('''
      INSERT INTO audio_files (audio_file_id, created_at, updated_at)
      VALUES ('file-a', 1, 1), ('file-b', 1, 1)
    ''');

    segments = DriftTrackAudioFileSegmentRepository(
      TrackAudioFileSegmentsDao(database),
    );
    preferences = DriftTrackSegmentPreferenceRepository(
      TrackSegmentPreferencesDao(database),
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('creates and reads a whole-file segment', () async {
    await segments.createSegment(
      segmentId: 'segment-a',
      trackId: 'track-a',
      audioFileId: 'file-a',
      cueSheetTrackId: null,
      startSample: null,
      endSample: null,
      createdAt: 10,
    );

    final segment = await segments.getById('segment-a');
    expect(segment, isNotNull);
    expect(segment!.isWholeFile, isTrue);
    expect(segment.trackId, 'track-a');
    expect(segment.audioFileId, 'file-a');
    expect(segment.isActive, isTrue);
    expect(
      (await segments.getActiveForTrack('track-a')).map((e) => e.segmentId),
      ['segment-a'],
    );
    expect(
      (await segments.getActiveForAudioFile('file-a'))
          .map((e) => e.segmentId),
      ['segment-a'],
    );
  });

  test('deactivates a segment and excludes it from active queries', () async {
    await segments.createSegment(
      segmentId: 'segment-a',
      trackId: 'track-a',
      audioFileId: 'file-a',
      cueSheetTrackId: null,
      startSample: null,
      endSample: null,
      createdAt: 10,
    );

    expect(
      await segments.setActive(segmentId: 'segment-a', isActive: false),
      isTrue,
    );
    expect(await segments.getActiveForTrack('track-a'), isEmpty);
    expect(
      await segments.setActive(segmentId: 'missing', isActive: false),
      isFalse,
    );
    expect((await segments.getById('segment-a'))!.isActive, isFalse);
  });

  test('preference is restricted to a segment belonging to the same Track',
      () async {
    await segments.createSegment(
      segmentId: 'segment-a',
      trackId: 'track-a',
      audioFileId: 'file-a',
      cueSheetTrackId: null,
      startSample: null,
      endSample: null,
      createdAt: 10,
    );
    await segments.createSegment(
      segmentId: 'segment-b',
      trackId: 'track-b',
      audioFileId: 'file-b',
      cueSheetTrackId: null,
      startSample: null,
      endSample: null,
      createdAt: 11,
    );

    expect(
      await preferences.setPreference(
        trackId: 'track-a',
        segmentId: 'segment-b',
        selectedAt: 20,
      ),
      isFalse,
    );
    expect(
      await preferences.setPreference(
        trackId: 'track-a',
        segmentId: 'missing',
        selectedAt: 20,
      ),
      isFalse,
    );
    expect(
      await preferences.setPreference(
        trackId: 'track-a',
        segmentId: 'segment-a',
        selectedAt: 21,
      ),
      isTrue,
    );

    final saved = await preferences.getByTrackId('track-a');
    expect(saved!.segmentId, 'segment-a');
    expect(saved.selectedAt, 21);

    expect(await preferences.clearPreference('track-a'), isTrue);
    expect(await preferences.getByTrackId('track-a'), isNull);
    expect(await preferences.clearPreference('track-a'), isFalse);
  });

  test('clears a preference by segment ID', () async {
    await segments.createSegment(
      segmentId: 'segment-a',
      trackId: 'track-a',
      audioFileId: 'file-a',
      cueSheetTrackId: null,
      startSample: null,
      endSample: null,
      createdAt: 10,
    );
    await preferences.setPreference(
      trackId: 'track-a',
      segmentId: 'segment-a',
      selectedAt: 21,
    );

    expect(
      await preferences.clearPreferenceForSegment('segment-a'),
      isTrue,
    );
    expect(await preferences.getByTrackId('track-a'), isNull);
    expect(
      await preferences.clearPreferenceForSegment('segment-a'),
      isFalse,
    );
  });
}
