
import 'package:drift/drift.dart';

import '../database.dart';

class MusicSourcesDao extends DatabaseAccessor<AppDatabase> {
  MusicSourcesDao(super.attachedDatabase);

  Future<List<MusicSource>> getActiveSources() {
    return (attachedDatabase.select(attachedDatabase.musicSources)
          ..where((source) => source.deletedAt.isNull())
          ..orderBy([
            (source) => OrderingTerm.asc(source.displayName),
          ]))
        .get();
  }

  Future<MusicSource?> getById(String sourceId) {
    return (attachedDatabase.select(attachedDatabase.musicSources)
          ..where((source) => source.sourceId.equals(sourceId)))
        .getSingleOrNull();
  }

  Future<int> addSource({
    required String sourceId,
    required String sourceUri,
    required String normalizedSourceUri,
    required String displayName,
    required String sourceType,
    required String accessStatus,
    required int addedAt,
    bool isEnabled = true,
    String? platformAccessDataJson,
  }) {
    return attachedDatabase.into(attachedDatabase.musicSources).insert(
          MusicSourcesCompanion.insert(
            sourceId: sourceId,
            sourceUri: sourceUri,
            normalizedSourceUri: normalizedSourceUri,
            displayName: displayName,
            sourceType: sourceType,
            accessStatus: accessStatus,
            isEnabled: Value(isEnabled ? 1 : 0),
            platformAccessDataJson: Value(platformAccessDataJson),
            addedAt: addedAt,
          ),
        );
  }

  Future<int> updateSourceLocationAndAccessData({
    required String sourceId,
    required String sourceUri,
    required String normalizedSourceUri,
    required String? platformAccessDataJson,
  }) {
    return (attachedDatabase.update(attachedDatabase.musicSources)
          ..where(
            (source) =>
                source.sourceId.equals(sourceId) &
                source.deletedAt.isNull(),
          ))
        .write(
      MusicSourcesCompanion(
        sourceUri: Value(sourceUri),
        normalizedSourceUri: Value(normalizedSourceUri),
        platformAccessDataJson: Value(platformAccessDataJson),
      ),
    );
  }

  Future<int> updateAccessStatus({
    required String sourceId,
    required String accessStatus,
  }) {
    return (attachedDatabase.update(attachedDatabase.musicSources)
          ..where(
            (source) =>
                source.sourceId.equals(sourceId) &
                source.deletedAt.isNull(),
          ))
        .write(
      MusicSourcesCompanion(
        accessStatus: Value(accessStatus),
      ),
    );
  }

  Future<int> setEnabled({
    required String sourceId,
    required bool enabled,
  }) {
    return (attachedDatabase.update(attachedDatabase.musicSources)
          ..where(
            (source) =>
                source.sourceId.equals(sourceId) &
                source.deletedAt.isNull(),
          ))
        .write(
      MusicSourcesCompanion(
        isEnabled: Value(enabled ? 1 : 0),
      ),
    );
  }

  Future<int> softDelete({
    required String sourceId,
    required int deletedAt,
  }) {
    return (attachedDatabase.update(attachedDatabase.musicSources)
          ..where(
            (source) =>
                source.sourceId.equals(sourceId) &
                source.deletedAt.isNull(),
          ))
        .write(
      MusicSourcesCompanion(
        deletedAt: Value(deletedAt),
      ),
    );
  }
}
