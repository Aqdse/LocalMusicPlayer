import 'package:drift/drift.dart';

import 'daos/albums_dao.dart';
import 'daos/artists_dao.dart';
import 'daos/artwork_assets_dao.dart';
import 'daos/audio_file_locations_dao.dart';
import 'daos/audio_file_metadata_dao.dart';
import 'daos/audio_file_registration_dao.dart';
import 'daos/audio_file_usage_stats_dao.dart';
import 'daos/audio_files_dao.dart';
import 'daos/music_sources_dao.dart';
import 'daos/playback_queue_dao.dart';
import 'daos/playback_state_dao.dart';
import 'daos/playlists_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/source_audio_files_dao.dart';
import 'daos/source_scan_dao.dart';
import 'daos/tags_dao.dart';
import 'daos/track_audio_file_preferences_dao.dart';
import 'daos/track_metadata_dao.dart';
import 'daos/track_redirects_dao.dart';
import 'daos/tracks_dao.dart';
import 'database_connection.dart';
import 'database.steps.dart' as steps;

export 'daos/playback_queue_dao.dart' show PlaybackQueueItemInput;

part 'database.g.dart';

@DriftDatabase(include: {'schema.drift'})
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? openConnection());

  late final MusicSourcesDao musicSourcesDao = MusicSourcesDao(this);
  late final SourceScanDao sourceScanDao = SourceScanDao(this);
  late final TracksDao tracksDao = TracksDao(this);
  late final AudioFilesDao audioFilesDao = AudioFilesDao(this);
  late final AudioFileLocationsDao audioFileLocationsDao =
      AudioFileLocationsDao(this);
  late final SourceAudioFilesDao sourceAudioFilesDao = SourceAudioFilesDao(
    this,
  );
  late final ArtworkAssetsDao artworkAssetsDao = ArtworkAssetsDao(this);
  late final AudioFileMetadataDao audioFileMetadataDao = AudioFileMetadataDao(
    this,
  );
  late final AudioFileRegistrationDao audioFileRegistrationDao =
      AudioFileRegistrationDao(this);
  late final TrackMetadataDao trackMetadataDao = TrackMetadataDao(this);
  late final ArtistsDao artistsDao = ArtistsDao(this);
  late final AlbumsDao albumsDao = AlbumsDao(this);
  late final PlaylistsDao playlistsDao = PlaylistsDao(this);
  late final TagsDao tagsDao = TagsDao(this);
  late final TrackAudioFilePreferencesDao trackAudioFilePreferencesDao =
      TrackAudioFilePreferencesDao(this);
  late final AudioFileUsageStatsDao audioFileUsageStatsDao =
      AudioFileUsageStatsDao(this);
  late final SettingsDao settingsDao = SettingsDao(this);
  late final PlaybackStateDao playbackStateDao = PlaybackStateDao(this);
  late final PlaybackQueueDao playbackQueueDao = PlaybackQueueDao(this);
  late final TrackRedirectsDao trackRedirectsDao = TrackRedirectsDao(this);

  @override
  int get schemaVersion => 6;

  Future<void> _createPlaybackStateTriggers() async {
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS clear_playback_state_before_track_delete
      BEFORE DELETE ON tracks
      FOR EACH ROW
      BEGIN
        UPDATE playback_state
        SET
          current_track_id = NULL,
          current_audio_file_id = NULL
        WHERE current_track_id = OLD.track_id;
      END;
    ''');

    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS clear_playback_audio_file_before_delete
      BEFORE DELETE ON audio_files
      FOR EACH ROW
      BEGIN
        UPDATE playback_state
        SET current_audio_file_id = NULL
        WHERE current_audio_file_id = OLD.audio_file_id
          AND current_track_id = OLD.track_id;
      END;
    ''');
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createPlaybackStateTriggers();
    },
    onUpgrade: steps.stepByStep(
      from1To2: (m, schema) async {
        await m.addColumn(schema.albums, schema.albums.albumType);
      },
      from2To3: (m, schema) async {
        await m.addColumn(
          schema.audioFileUsageStats,
          schema.audioFileUsageStats.totalPlayedMs,
        );
      },
      from3To4: (m, schema) async {
        await _createPlaybackStateTriggers();
      },
      from4To5: (m, schema) async {
        await m.createIndex(schema.audioFileLocationsOneCurrentPerFileUq);
      },
      from5To6: (m, schema) async {
        await customStatement(
          'ALTER TABLE source_audio_files ADD COLUMN last_seen_scan_id TEXT',
        );
        await customStatement(
          'UPDATE source_audio_files '
          'SET last_seen_scan_id = last_scan_id',
        );
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
