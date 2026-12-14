import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/models/v6_audio_file_registration.dart';
import 'package:local_music_player/core/database/schema_v6_database.dart';
import 'package:local_music_player/core/database/v6/drift_v6_audio_file_lookup_repository.dart';
import 'package:local_music_player/core/database/v6/drift_v6_audio_file_registration_repository.dart';
import 'package:local_music_player/core/database/v6/v6_audio_file_lookup_dao.dart';
import 'package:local_music_player/core/database/v6/v6_audio_file_registration_dao.dart';
import 'package:local_music_player/features/media_library/domain/v6_track_segment_resolver.dart';
import 'package:local_music_player/features/media_library/scanner/v6_audio_file_registration_coordinator.dart';

void main() {
  group('V6AudioFileRegistrationCoordinator with Drift repositories', () {
    late SchemaV6Database db;
    late V6AudioFileRegistrationCoordinator coordinator;
    late DriftV6AudioFileRegistrationRepository registrationRepository;

    setUp(() async {
      db = SchemaV6Database(NativeDatabase.memory());

      final lookupRepository = DriftV6AudioFileLookupRepository(
        V6AudioFileLookupDao(db),
      );
      registrationRepository = DriftV6AudioFileRegistrationRepository(
        V6AudioFileRegistrationDao(db),
      );

      var nextId = 0;
      coordinator = V6AudioFileRegistrationCoordinator(
        lookupRepository: lookupRepository,
        registrationRepository: registrationRepository,
        segmentResolver: V6TrackSegmentResolver(
          createId: () => 'generated-${nextId++}',
        ),
        createId: () => 'physical-${nextId++}',
      );

      await db.customStatement("""
        INSERT INTO music_sources (
          source_id, source_uri, normalized_source_uri, display_name,
          source_type, access_status, is_enabled, added_at
        ) VALUES
          ('source-a', 'file:///music', 'file:///music', 'Music A',
            'folder', 'available', 1, 1000),
          ('source-b', 'file:///', 'file:///', 'Music B',
            'folder', 'available', 1, 1000)
      """);
      await db.customStatement("""
        INSERT INTO source_scan_runs (
          scan_id, source_id, scan_type, status, started_at, updated_at
        ) VALUES
          ('scan-a', 'source-a', 'full', 'running', 2000, 2000),
          ('scan-b', 'source-b', 'full', 'running', 2000, 2000)
      """);
    });

    tearDown(() => db.close());

    test(
      'registers one physical file and one Track across two Sources',
      () async {
        const uri = 'file:///music/shared.flac';
        const technical = V6AudioFileTechnicalSnapshot(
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
        );

        final first = await coordinator.registerObservation(
          sourceId: 'source-a',
          scanId: 'scan-a',
          locationUri: uri,
          normalizedUri: uri,
          relativePath: 'shared.flac',
          observedAt: 3000,
          updatedAt: 3010,
          technical: technical,
          processingCompleted: true,
        );

        expect(first.isSuccessful, isTrue);
        final firstSuccess =
            first.registration as V6AudioFileRegistrationSuccess;
        expect(firstSuccess.audioFileCreated, isTrue);
        expect(firstSuccess.associationCreated, isTrue);
        expect(firstSuccess.segmentCreated, isTrue);

        final second = await coordinator.registerObservation(
          sourceId: 'source-b',
          scanId: 'scan-b',
          locationUri: uri,
          normalizedUri: uri,
          relativePath: 'shared.flac',
          observedAt: 3100,
          updatedAt: 3110,
          technical: technical,
          processingCompleted: true,
        );

        expect(second.isSuccessful, isTrue);
        final secondSuccess =
            second.registration as V6AudioFileRegistrationSuccess;
        expect(second.audioFileId, first.audioFileId);
        expect(secondSuccess.audioFileCreated, isFalse);
        expect(secondSuccess.locationAction, V6AudioFileLocationAction.reused);
        expect(secondSuccess.associationCreated, isTrue);
        expect(secondSuccess.segmentCreated, isFalse);
        expect(secondSuccess.trackId, firstSuccess.trackId);
        expect(secondSuccess.segmentId, firstSuccess.segmentId);

        final audioFiles = await db.customSelect(
          'SELECT audio_file_id FROM audio_files',
        ).get();
        expect(audioFiles, hasLength(1));
        expect(audioFiles.single.read<String>('audio_file_id'), first.audioFileId);

        final locations = await db.customSelect(
          'SELECT location_id, audio_file_id, is_current FROM audio_file_locations',
        ).get();
        expect(locations, hasLength(1));
        expect(locations.single.read<String>('audio_file_id'), first.audioFileId);
        expect(locations.single.read<int>('is_current'), 1);

        final associations = await db.customSelect(
          '''
          SELECT source_id, audio_file_id, location_id, last_scan_id
          FROM source_audio_files
          ORDER BY source_id
          ''',
        ).get();
        expect(associations, hasLength(2));
        expect(
          associations.map((row) => row.read<String>('source_id')).toList(),
          ['source-a', 'source-b'],
        );
        for (final association in associations) {
          expect(
            association.read<String>('audio_file_id'),
            first.audioFileId,
          );
          expect(association.read<String>('location_id'), firstSuccess.locationId);
        }
        expect(associations[0].read<String>('last_scan_id'), 'scan-a');
        expect(associations[1].read<String>('last_scan_id'), 'scan-b');

        final tracks = await db.customSelect(
          'SELECT track_id FROM tracks',
        ).get();
        expect(tracks, hasLength(1));
        final segments = await db.customSelect(
          'SELECT segment_id, track_id, audio_file_id FROM track_audio_file_segments',
        ).get();
        expect(segments, hasLength(1));
        expect(segments.single.read<String>('track_id'), firstSuccess.trackId);
        expect(segments.single.read<String>('audio_file_id'), first.audioFileId);
      },
    );

    test(
      'preserves AudioFile and Track identity for an explicitly confirmed move',
      () async {
        await db.customStatement("""
          INSERT INTO audio_files (
            audio_file_id, file_size, modified_at, format, codec,
            duration_ms, bitrate, sample_rate, total_samples, channels,
            bit_depth, created_at, updated_at
          ) VALUES (
            'audio-moved', 4096, 2500, 'flac', 'flac',
            180000, 900000, 44100, 7938000, 2, 24, 1500, 1500
          )
        """);
        await db.customStatement("""
          INSERT INTO audio_file_locations (
            location_id, audio_file_id, location_uri, normalized_uri,
            is_current, valid_from
          ) VALUES (
            'location-old', 'audio-moved',
            'file:///music/old-name.flac',
            'file:///music/old-name.flac', 1, 1600
          )
        """);
        await db.customStatement("""
          INSERT INTO source_audio_files (
            source_id, audio_file_id, location_id, first_seen_at,
            last_seen_at, last_scan_id, presence_status
          ) VALUES (
            'source-a', 'audio-moved', 'location-old',
            1600, 1700, 'scan-a', 'present'
          )
        """);
        await db.customStatement("""
          INSERT INTO tracks (track_id, created_at, updated_at)
          VALUES ('track-moved', 1700, 1700)
        """);
        await db.customStatement("""
          INSERT INTO track_audio_file_segments (
            segment_id, track_id, audio_file_id, created_at
          ) VALUES ('segment-moved', 'track-moved', 'audio-moved', 1700)
        """);

        const newUri = 'file:///music/new-name.flac';
        const technical = V6AudioFileTechnicalSnapshot(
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
        );

        final outcome = await coordinator.registerObservation(
          sourceId: 'source-a',
          scanId: 'scan-a',
          locationUri: newUri,
          normalizedUri: newUri,
          relativePath: 'new-name.flac',
          observedAt: 4000,
          updatedAt: 4010,
          technical: technical,
          processingCompleted: true,
          confirmedAudioFileId: 'audio-moved',
        );

        expect(outcome.isSuccessful, isTrue);
        expect(outcome.audioFileId, 'audio-moved');
        final success = outcome.registration as V6AudioFileRegistrationSuccess;
        expect(success.audioFileCreated, isFalse);
        expect(success.locationAction, V6AudioFileLocationAction.moved);
        expect(success.locationId, isNot('location-old'));
        expect(success.trackId, 'track-moved');
        expect(success.segmentId, 'segment-moved');
        expect(success.segmentCreated, isFalse);

        final locations = await db.customSelect("""
          SELECT location_id, normalized_uri, is_current
          FROM audio_file_locations
          WHERE audio_file_id = 'audio-moved'
          ORDER BY valid_from
        """).get();
        expect(locations, hasLength(2));
        expect(locations[0].read<int>('is_current'), 0);
        expect(locations[1].read<int>('is_current'), 1);
        expect(
          locations[1].read<String>('normalized_uri'),
          newUri,
        );

        expect(
          await db.customSelect('SELECT * FROM audio_files').get(),
          hasLength(1),
        );
        expect(
          await db.customSelect('SELECT * FROM tracks').get(),
          hasLength(1),
        );
        expect(
          await db.customSelect('SELECT * FROM track_audio_file_segments').get(),
          hasLength(1),
        );
      },
    );
 
    test(
      'a new URI without explicit identity confirmation creates a different AudioFile',
      () async {
        const technical = V6AudioFileTechnicalSnapshot(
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
        );

        final original = await coordinator.registerObservation(
          sourceId: 'source-a',
          scanId: 'scan-a',
          locationUri: 'file:///music/original.flac',
          normalizedUri: 'file:///music/original.flac',
          relativePath: 'original.flac',
          observedAt: 3000,
          updatedAt: 3010,
          technical: technical,
          processingCompleted: false,
        );
        expect(original.isSuccessful, isTrue);

        final differentPath = await coordinator.registerObservation(
          sourceId: 'source-a',
          scanId: 'scan-a',
          locationUri: 'file:///music/renamed.flac',
          normalizedUri: 'file:///music/renamed.flac',
          relativePath: 'renamed.flac',
          observedAt: 4000,
          updatedAt: 4010,
          technical: technical,
          processingCompleted: false,
        );

        expect(differentPath.isSuccessful, isTrue);
        expect(differentPath.audioFileId, isNot(original.audioFileId));

        final audioFiles = await db.customSelect(
          'SELECT audio_file_id FROM audio_files ORDER BY audio_file_id',
        ).get();
        expect(audioFiles, hasLength(2));
        expect(
          audioFiles.map((row) => row.read<String>('audio_file_id')).toSet(),
          {original.audioFileId, differentPath.audioFileId},
        );

        final locations = await db.customSelect(
          '''
          SELECT audio_file_id, normalized_uri, is_current
          FROM audio_file_locations
          ORDER BY normalized_uri
          ''',
        ).get();
        expect(locations, hasLength(2));
        expect(locations[0].read<String>('audio_file_id'), original.audioFileId);
        expect(locations[0].read<String>('normalized_uri'), 'file:///music/original.flac');
        expect(locations[0].read<int>('is_current'), 1);
        expect(locations[1].read<String>('audio_file_id'), differentPath.audioFileId);
        expect(locations[1].read<String>('normalized_uri'), 'file:///music/renamed.flac');
        expect(locations[1].read<int>('is_current'), 1);
      },
    );

  });
}
