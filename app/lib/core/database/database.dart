
import 'package:drift/drift.dart';

import 'daos/music_sources_dao.dart';
import 'daos/source_scan_dao.dart';
import 'database_connection.dart';

part 'database.g.dart';

@DriftDatabase(include: {'schema.drift'})
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? openConnection());

  late final MusicSourcesDao musicSourcesDao =
      MusicSourcesDao(this);

  late final SourceScanDao sourceScanDao =
      SourceScanDao(this);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
