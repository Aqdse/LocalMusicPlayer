import 'package:drift/drift.dart';

import 'daos/artists_dao.dart';
import 'daos/artwork_assets_dao.dart';
import 'daos/audio_file_locations_dao.dart';
import 'daos/audio_file_metadata_dao.dart';
import 'daos/audio_files_dao.dart';
import 'daos/music_sources_dao.dart';
import 'daos/source_audio_files_dao.dart';
import 'daos/source_scan_dao.dart';
import 'daos/track_metadata_dao.dart';
import 'daos/tracks_dao.dart';
import 'database_connection.dart';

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

  late final TrackMetadataDao trackMetadataDao = TrackMetadataDao(this);

  late final ArtistsDao artistsDao = ArtistsDao(this);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
