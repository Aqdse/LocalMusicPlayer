import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/database.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v4.dart' as v4;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    const versions = GeneratedHelper.versions;

    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());

            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test('migration from v1 to v2 does not corrupt data', () async {
    final oldMusicSourcesData = <v1.MusicSourcesData>[];
    final expectedNewMusicSourcesData = <v2.MusicSourcesData>[];

    final oldSourceScanRunsData = <v1.SourceScanRunsData>[];
    final expectedNewSourceScanRunsData = <v2.SourceScanRunsData>[];

    final oldSourceScanStateData = <v1.SourceScanStateData>[];
    final expectedNewSourceScanStateData = <v2.SourceScanStateData>[];

    final oldTracksData = <v1.TracksData>[];
    final expectedNewTracksData = <v2.TracksData>[];

    final oldAudioFilesData = <v1.AudioFilesData>[];
    final expectedNewAudioFilesData = <v2.AudioFilesData>[];

    final oldAudioFileLocationsData = <v1.AudioFileLocationsData>[];
    final expectedNewAudioFileLocationsData = <v2.AudioFileLocationsData>[];

    final oldSourceAudioFilesData = <v1.SourceAudioFilesData>[];
    final expectedNewSourceAudioFilesData = <v2.SourceAudioFilesData>[];

    final oldArtworkAssetsData = <v1.ArtworkAssetsData>[];
    final expectedNewArtworkAssetsData = <v2.ArtworkAssetsData>[];

    final oldAudioFileMetadataData = <v1.AudioFileMetadataData>[];
    final expectedNewAudioFileMetadataData = <v2.AudioFileMetadataData>[];

    final oldTrackMetadataData = <v1.TrackMetadataData>[];
    final expectedNewTrackMetadataData = <v2.TrackMetadataData>[];

    final oldArtistsData = <v1.ArtistsData>[];
    final expectedNewArtistsData = <v2.ArtistsData>[];

    final oldAlbumsData = <v1.AlbumsData>[
      v1.AlbumsData(
        albumId: 'album-migration-test',
        title: 'Migration Test Album',
        normalizedTitle: 'migration test album',
        releaseYear: 2020,
        releaseDate: '2020-05-15',
        edition: 'Standard',
        label: 'Test Label',
        catalogNumber: 'TEST-001',
        createdAt: 1000,
        updatedAt: 2000,
      ),
    ];

    final expectedNewAlbumsData = <v2.AlbumsData>[
      v2.AlbumsData(
        albumId: 'album-migration-test',
        title: 'Migration Test Album',
        normalizedTitle: 'migration test album',
        releaseYear: 2020,
        releaseDate: '2020-05-15',
        albumType: null,
        edition: 'Standard',
        label: 'Test Label',
        catalogNumber: 'TEST-001',
        createdAt: 1000,
        updatedAt: 2000,
      ),
    ];

    final oldTrackArtistsData = <v1.TrackArtistsData>[];
    final expectedNewTrackArtistsData = <v2.TrackArtistsData>[];

    final oldTrackAlbumsData = <v1.TrackAlbumsData>[];
    final expectedNewTrackAlbumsData = <v2.TrackAlbumsData>[];

    final oldAlbumArtistsData = <v1.AlbumArtistsData>[];
    final expectedNewAlbumArtistsData = <v2.AlbumArtistsData>[];

    final oldPlaylistsData = <v1.PlaylistsData>[];
    final expectedNewPlaylistsData = <v2.PlaylistsData>[];

    final oldPlaylistItemsData = <v1.PlaylistItemsData>[];
    final expectedNewPlaylistItemsData = <v2.PlaylistItemsData>[];

    final oldTagsData = <v1.TagsData>[];
    final expectedNewTagsData = <v2.TagsData>[];

    final oldTrackTagsData = <v1.TrackTagsData>[];
    final expectedNewTrackTagsData = <v2.TrackTagsData>[];

    final oldTrackAudioFilePreferencesData =
        <v1.TrackAudioFilePreferencesData>[];
    final expectedNewTrackAudioFilePreferencesData =
        <v2.TrackAudioFilePreferencesData>[];

    final oldAudioFileUsageStatsData = <v1.AudioFileUsageStatsData>[];
    final expectedNewAudioFileUsageStatsData = <v2.AudioFileUsageStatsData>[];

    final oldSettingsData = <v1.SettingsData>[];
    final expectedNewSettingsData = <v2.SettingsData>[];

    final oldPlaybackStateData = <v1.PlaybackStateData>[];
    final expectedNewPlaybackStateData = <v2.PlaybackStateData>[];

    final oldPlaybackQueueItemsData = <v1.PlaybackQueueItemsData>[];
    final expectedNewPlaybackQueueItemsData = <v2.PlaybackQueueItemsData>[];

    final oldTrackRedirectsData = <v1.TrackRedirectsData>[];
    final expectedNewTrackRedirectsData = <v2.TrackRedirectsData>[];

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.musicSources, oldMusicSourcesData);
        batch.insertAll(oldDb.sourceScanRuns, oldSourceScanRunsData);
        batch.insertAll(oldDb.sourceScanState, oldSourceScanStateData);
        batch.insertAll(oldDb.tracks, oldTracksData);
        batch.insertAll(oldDb.audioFiles, oldAudioFilesData);
        batch.insertAll(oldDb.audioFileLocations, oldAudioFileLocationsData);
        batch.insertAll(oldDb.sourceAudioFiles, oldSourceAudioFilesData);
        batch.insertAll(oldDb.artworkAssets, oldArtworkAssetsData);
        batch.insertAll(oldDb.audioFileMetadata, oldAudioFileMetadataData);
        batch.insertAll(oldDb.trackMetadata, oldTrackMetadataData);
        batch.insertAll(oldDb.artists, oldArtistsData);
        batch.insertAll(oldDb.albums, oldAlbumsData);
        batch.insertAll(oldDb.trackArtists, oldTrackArtistsData);
        batch.insertAll(oldDb.trackAlbums, oldTrackAlbumsData);
        batch.insertAll(oldDb.albumArtists, oldAlbumArtistsData);
        batch.insertAll(oldDb.playlists, oldPlaylistsData);
        batch.insertAll(oldDb.playlistItems, oldPlaylistItemsData);
        batch.insertAll(oldDb.tags, oldTagsData);
        batch.insertAll(oldDb.trackTags, oldTrackTagsData);
        batch.insertAll(
          oldDb.trackAudioFilePreferences,
          oldTrackAudioFilePreferencesData,
        );
        batch.insertAll(oldDb.audioFileUsageStats, oldAudioFileUsageStatsData);
        batch.insertAll(oldDb.settings, oldSettingsData);
        batch.insertAll(oldDb.playbackState, oldPlaybackStateData);
        batch.insertAll(oldDb.playbackQueueItems, oldPlaybackQueueItemsData);
        batch.insertAll(oldDb.trackRedirects, oldTrackRedirectsData);
      },
      validateItems: (newDb) async {
        expect(
          expectedNewMusicSourcesData,
          await newDb.select(newDb.musicSources).get(),
        );
        expect(
          expectedNewSourceScanRunsData,
          await newDb.select(newDb.sourceScanRuns).get(),
        );
        expect(
          expectedNewSourceScanStateData,
          await newDb.select(newDb.sourceScanState).get(),
        );
        expect(expectedNewTracksData, await newDb.select(newDb.tracks).get());
        expect(
          expectedNewAudioFilesData,
          await newDb.select(newDb.audioFiles).get(),
        );
        expect(
          expectedNewAudioFileLocationsData,
          await newDb.select(newDb.audioFileLocations).get(),
        );
        expect(
          expectedNewSourceAudioFilesData,
          await newDb.select(newDb.sourceAudioFiles).get(),
        );
        expect(
          expectedNewArtworkAssetsData,
          await newDb.select(newDb.artworkAssets).get(),
        );
        expect(
          expectedNewAudioFileMetadataData,
          await newDb.select(newDb.audioFileMetadata).get(),
        );
        expect(
          expectedNewTrackMetadataData,
          await newDb.select(newDb.trackMetadata).get(),
        );
        expect(expectedNewArtistsData, await newDb.select(newDb.artists).get());
        expect(expectedNewAlbumsData, await newDb.select(newDb.albums).get());
        expect(
          expectedNewTrackArtistsData,
          await newDb.select(newDb.trackArtists).get(),
        );
        expect(
          expectedNewTrackAlbumsData,
          await newDb.select(newDb.trackAlbums).get(),
        );
        expect(
          expectedNewAlbumArtistsData,
          await newDb.select(newDb.albumArtists).get(),
        );
        expect(
          expectedNewPlaylistsData,
          await newDb.select(newDb.playlists).get(),
        );
        expect(
          expectedNewPlaylistItemsData,
          await newDb.select(newDb.playlistItems).get(),
        );
        expect(expectedNewTagsData, await newDb.select(newDb.tags).get());
        expect(
          expectedNewTrackTagsData,
          await newDb.select(newDb.trackTags).get(),
        );
        expect(
          expectedNewTrackAudioFilePreferencesData,
          await newDb.select(newDb.trackAudioFilePreferences).get(),
        );
        expect(
          expectedNewAudioFileUsageStatsData,
          await newDb.select(newDb.audioFileUsageStats).get(),
        );
        expect(
          expectedNewSettingsData,
          await newDb.select(newDb.settings).get(),
        );
        expect(
          expectedNewPlaybackStateData,
          await newDb.select(newDb.playbackState).get(),
        );
        expect(
          expectedNewPlaybackQueueItemsData,
          await newDb.select(newDb.playbackQueueItems).get(),
        );
        expect(
          expectedNewTrackRedirectsData,
          await newDb.select(newDb.trackRedirects).get(),
        );
      },
    );
  });

  test('migration from v2 to v3 preserves usage stats and initializes total played time', () async {
    final oldAudioFilesData = <v2.AudioFilesData>[
      v2.AudioFilesData(
        audioFileId: 'audio-file-migration-test',
        createdAt: 1000,
        updatedAt: 2000,
      ),
    ];

    final oldAudioFileUsageStatsData = <v2.AudioFileUsageStatsData>[
      v2.AudioFileUsageStatsData(
        audioFileId: 'audio-file-migration-test',
        playCount: 7,
        lastUsedAt: 3000,
        updatedAt: 4000,
      ),
    ];

    final expectedNewAudioFilesData = <v3.AudioFilesData>[
      v3.AudioFilesData(
        audioFileId: 'audio-file-migration-test',
        createdAt: 1000,
        updatedAt: 2000,
      ),
    ];

    final expectedNewAudioFileUsageStatsData = <v3.AudioFileUsageStatsData>[
      v3.AudioFileUsageStatsData(
        audioFileId: 'audio-file-migration-test',
        playCount: 7,
        totalPlayedMs: 0,
        lastUsedAt: 3000,
        updatedAt: 4000,
      ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 3,
      createOld: v2.DatabaseAtV2.new,
      createNew: v3.DatabaseAtV3.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.audioFiles, oldAudioFilesData);
        batch.insertAll(oldDb.audioFileUsageStats, oldAudioFileUsageStatsData);
      },
      validateItems: (newDb) async {
        expect(
          expectedNewAudioFilesData,
          await newDb.select(newDb.audioFiles).get(),
        );
        expect(
          expectedNewAudioFileUsageStatsData,
          await newDb.select(newDb.audioFileUsageStats).get(),
        );
      },
    );
  });

  test(
    'migration from v3 to v4 preserves playback state and installs triggers',
    () async {
      final oldTracksData = <v3.TracksData>[
        v3.TracksData(
          trackId: 'track-migration-test',
          createdAt: 1000,
          updatedAt: 2000,
          recordStatus: 'active',
        ),
      ];

      final oldAudioFilesData = <v3.AudioFilesData>[
        v3.AudioFilesData(
          audioFileId: 'audio-migration-test',
          trackId: 'track-migration-test',
          createdAt: 1000,
          updatedAt: 2000,
        ),
      ];

      final oldPlaybackStateData = <v3.PlaybackStateData>[
        v3.PlaybackStateData(
          stateId: 1,
          currentTrackId: 'track-migration-test',
          currentAudioFileId: 'audio-migration-test',
          positionMs: 30000,
          volume: 0.5,
          repeatMode: 'all',
          shuffleEnabled: 0,
          wasPlaying: 1,
          updatedAt: 3000,
        ),
      ];

      final expectedNewTracksData = <v4.TracksData>[
        v4.TracksData(
          trackId: 'track-migration-test',
          createdAt: 1000,
          updatedAt: 2000,
          recordStatus: 'active',
        ),
      ];

      final expectedNewAudioFilesData = <v4.AudioFilesData>[
        v4.AudioFilesData(
          audioFileId: 'audio-migration-test',
          trackId: 'track-migration-test',
          createdAt: 1000,
          updatedAt: 2000,
        ),
      ];

      final expectedNewPlaybackStateData = <v4.PlaybackStateData>[
        v4.PlaybackStateData(
          stateId: 1,
          currentTrackId: 'track-migration-test',
          currentAudioFileId: 'audio-migration-test',
          positionMs: 30000,
          volume: 0.5,
          repeatMode: 'all',
          shuffleEnabled: 0,
          wasPlaying: 1,
          updatedAt: 3000,
        ),
      ];

      await verifier.testWithDataIntegrity(
        oldVersion: 3,
        newVersion: 4,
        createOld: v3.DatabaseAtV3.new,
        createNew: v4.DatabaseAtV4.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insertAll(oldDb.tracks, oldTracksData);
          batch.insertAll(oldDb.audioFiles, oldAudioFilesData);
          batch.insertAll(oldDb.playbackState, oldPlaybackStateData);
        },
        validateItems: (newDb) async {
          expect(expectedNewTracksData, await newDb.select(newDb.tracks).get());
          expect(
            expectedNewAudioFilesData,
            await newDb.select(newDb.audioFiles).get(),
          );
          expect(
            expectedNewPlaybackStateData,
            await newDb.select(newDb.playbackState).get(),
          );

          await newDb.customStatement(
            'DELETE FROM audio_files WHERE audio_file_id = ?',
            ['audio-migration-test'],
          );

          var states = await newDb.select(newDb.playbackState).get();
          expect(states, hasLength(1));

          var state = states.single;
          expect(state.currentTrackId, 'track-migration-test');
          expect(state.currentAudioFileId, isNull);
          expect(state.positionMs, 30000);
          expect(state.volume, 0.5);
          expect(state.repeatMode, 'all');
          expect(state.shuffleEnabled, 0);
          expect(state.wasPlaying, 1);
          expect(state.updatedAt, 3000);

          await newDb.customStatement('DELETE FROM tracks WHERE track_id = ?', [
            'track-migration-test',
          ]);

          states = await newDb.select(newDb.playbackState).get();
          expect(states, hasLength(1));

          state = states.single;
          expect(state.currentTrackId, isNull);
          expect(state.currentAudioFileId, isNull);
          expect(state.positionMs, 30000);
          expect(state.volume, 0.5);
          expect(state.repeatMode, 'all');
          expect(state.shuffleEnabled, 0);
          expect(state.wasPlaying, 1);
          expect(state.updatedAt, 3000);
        },
      );
    },
  );
}
