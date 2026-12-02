import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';

import 'generated/schema.dart';
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('migration from v4 to v5 preserves locations and adds current '
      'location constraint', () async {
    final oldAudioFilesData = <v4.AudioFilesData>[
      v4.AudioFilesData(
        audioFileId: 'audio-migration-test',
        createdAt: 1000,
        updatedAt: 2000,
      ),
    ];

    final oldAudioFileLocationsData = <v4.AudioFileLocationsData>[
      v4.AudioFileLocationsData(
        locationId: 'location-history',
        audioFileId: 'audio-migration-test',
        locationUri: '/music/old/song.flac',
        normalizedUri: '/music/old/song.flac',
        isCurrent: 0,
        validFrom: 1000,
        validTo: 2000,
      ),
      v4.AudioFileLocationsData(
        locationId: 'location-current',
        audioFileId: 'audio-migration-test',
        locationUri: '/music/current/song.flac',
        normalizedUri: '/music/current/song.flac',
        isCurrent: 1,
        validFrom: 2000,
      ),
    ];

    final expectedAudioFilesData = <v5.AudioFilesData>[
      v5.AudioFilesData(
        audioFileId: 'audio-migration-test',
        createdAt: 1000,
        updatedAt: 2000,
      ),
    ];

    final expectedAudioFileLocationsData = <v5.AudioFileLocationsData>[
      v5.AudioFileLocationsData(
        locationId: 'location-history',
        audioFileId: 'audio-migration-test',
        locationUri: '/music/old/song.flac',
        normalizedUri: '/music/old/song.flac',
        isCurrent: 0,
        validFrom: 1000,
        validTo: 2000,
      ),
      v5.AudioFileLocationsData(
        locationId: 'location-current',
        audioFileId: 'audio-migration-test',
        locationUri: '/music/current/song.flac',
        normalizedUri: '/music/current/song.flac',
        isCurrent: 1,
        validFrom: 2000,
      ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 4,
      newVersion: 5,
      createOld: v4.DatabaseAtV4.new,
      createNew: v5.DatabaseAtV5.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.audioFiles, oldAudioFilesData);
        batch.insertAll(oldDb.audioFileLocations, oldAudioFileLocationsData);
      },
      validateItems: (newDb) async {
        expect(
          expectedAudioFilesData,
          await newDb.select(newDb.audioFiles).get(),
        );

        expect(
          expectedAudioFileLocationsData,
          await newDb.select(newDb.audioFileLocations).get(),
        );

        // A second current location for the same Audio File must be rejected.
        await expectLater(
          newDb.customStatement(
            '''
            INSERT INTO audio_file_locations (
              location_id,
              audio_file_id,
              location_uri,
              normalized_uri,
              is_current,
              valid_from,
              valid_to
            ) VALUES (?, ?, ?, ?, ?, ?, ?)
            ''',
            [
              'location-second-current',
              'audio-migration-test',
              '/music/another/song.flac',
              '/music/another/song.flac',
              1,
              3000,
              null,
            ],
          ),
          throwsA(anything),
        );

        // A historical location must still be allowed.
        await newDb.customStatement(
          '''
          INSERT INTO audio_file_locations (
            location_id,
            audio_file_id,
            location_uri,
            normalized_uri,
            is_current,
            valid_from,
            valid_to
          ) VALUES (?, ?, ?, ?, ?, ?, ?)
          ''',
          [
            'location-another-history',
            'audio-migration-test',
            '/music/previous/song.flac',
            '/music/previous/song.flac',
            0,
            500,
            900,
          ],
        );

        final locations = await newDb.select(newDb.audioFileLocations).get();

        expect(locations, hasLength(3));
      },
    );
  });
}
