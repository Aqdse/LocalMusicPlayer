import 'package:drift/drift.dart';

import '../database.dart';

class TagsDao extends DatabaseAccessor<AppDatabase> {
  TagsDao(super.attachedDatabase);

  /// Creates a user-defined Tag.
  ///
  /// Name normalization is performed by the application layer.
  /// Duplicate normalized names are rejected by the database.
  Future<int> createTag({
    required String tagId,
    required String name,
    required String normalizedName,
    String? color,
    required int createdAt,
    required int updatedAt,
  }) {
    return attachedDatabase
        .into(attachedDatabase.tags)
        .insert(
          TagsCompanion.insert(
            tagId: tagId,
            name: name,
            normalizedName: normalizedName,
            color: Value(color),
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
        );
  }

  /// Returns a Tag by ID, or null if it does not exist.
  Future<Tag?> getById(String tagId) {
    return (attachedDatabase.select(
      attachedDatabase.tags,
    )..where((tag) => tag.tagId.equals(tagId))).getSingleOrNull();
  }

  /// Returns Tags matching the supplied IDs.
  ///
  /// An empty ID list returns an empty result.
  /// Results are ordered by creation time, then by Tag ID.
  Future<List<Tag>> getByIds(List<String> tagIds) {
    if (tagIds.isEmpty) {
      return Future.value([]);
    }

    return (attachedDatabase.select(attachedDatabase.tags)
          ..where((tag) => tag.tagId.isIn(tagIds))
          ..orderBy([
            (tag) => OrderingTerm.asc(tag.createdAt),
            (tag) => OrderingTerm.asc(tag.tagId),
          ]))
        .get();
  }

  /// Returns a Tag with the exact normalized name, or null.
  ///
  /// Normalized names are unique in the database.
  Future<Tag?> getByNormalizedName(String normalizedName) {
    return (attachedDatabase.select(attachedDatabase.tags)
          ..where((tag) => tag.normalizedName.equals(normalizedName)))
        .getSingleOrNull();
  }

  /// Returns all Tags in deterministic order.
  Future<List<Tag>> getAll() {
    return (attachedDatabase.select(attachedDatabase.tags)..orderBy([
          (tag) => OrderingTerm.asc(tag.normalizedName),
          (tag) => OrderingTerm.asc(tag.name),
          (tag) => OrderingTerm.asc(tag.tagId),
        ]))
        .get();
  }

  /// Updates a Tag's name, normalized name, color and update timestamp.
  ///
  /// The color is replaced as supplied, including being set to null.
  /// Returns 0 if the Tag does not exist.
  Future<int> updateTag({
    required String tagId,
    required String name,
    required String normalizedName,
    required String? color,
    required int updatedAt,
  }) {
    return (attachedDatabase.update(
      attachedDatabase.tags,
    )..where((tag) => tag.tagId.equals(tagId))).write(
      TagsCompanion(
        name: Value(name),
        normalizedName: Value(normalizedName),
        color: Value(color),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  /// Deletes a Tag.
  ///
  /// Track Tag relationships are deleted by the database's ON DELETE CASCADE.
  /// Tracks are not deleted.
  ///
  /// Returns 0 if the Tag does not exist.
  Future<int> deleteTag(String tagId) {
    return (attachedDatabase.delete(
      attachedDatabase.tags,
    )..where((tag) => tag.tagId.equals(tagId))).go();
  }

  /// Assigns a Tag to a Track.
  ///
  /// Duplicate assignments are rejected by the database's composite
  /// primary key (track_id, tag_id).
  Future<int> addTagToTrack({
    required String trackId,
    required String tagId,
    required int assignedAt,
  }) {
    return attachedDatabase
        .into(attachedDatabase.trackTags)
        .insert(
          TrackTagsCompanion.insert(
            trackId: trackId,
            tagId: tagId,
            assignedAt: assignedAt,
          ),
        );
  }

  /// Returns the Tags assigned to a Track.
  ///
  /// Results are ordered by normalized name, name and Tag ID.
  Future<List<Tag>> getTagsForTrack(String trackId) {
    final query = attachedDatabase.select(attachedDatabase.tags).join([
      innerJoin(
        attachedDatabase.trackTags,
        attachedDatabase.trackTags.tagId.equalsExp(attachedDatabase.tags.tagId),
      ),
    ]);

    query.where(attachedDatabase.trackTags.trackId.equals(trackId));

    query.orderBy([
      OrderingTerm.asc(attachedDatabase.tags.normalizedName),
      OrderingTerm.asc(attachedDatabase.tags.name),
      OrderingTerm.asc(attachedDatabase.tags.tagId),
    ]);

    return query.map((row) => row.readTable(attachedDatabase.tags)).get();
  }

  /// Returns Tracks assigned to a Tag.
  ///
  /// Results are ordered by creation time, then by Track ID.
  Future<List<Track>> getTracksForTag(String tagId) {
    final query = attachedDatabase.select(attachedDatabase.tracks).join([
      innerJoin(
        attachedDatabase.trackTags,
        attachedDatabase.trackTags.trackId.equalsExp(
          attachedDatabase.tracks.trackId,
        ),
      ),
    ]);

    query.where(attachedDatabase.trackTags.tagId.equals(tagId));

    query.orderBy([
      OrderingTerm.asc(attachedDatabase.tracks.createdAt),
      OrderingTerm.asc(attachedDatabase.tracks.trackId),
    ]);

    return query.map((row) => row.readTable(attachedDatabase.tracks)).get();
  }

  /// Removes a Tag assignment from a Track.
  ///
  /// Neither the Tag nor the Track is deleted.
  /// Returns 0 if the assignment does not exist.
  Future<int> removeTagFromTrack({
    required String trackId,
    required String tagId,
  }) {
    return (attachedDatabase.delete(attachedDatabase.trackTags)..where(
          (link) => link.trackId.equals(trackId) & link.tagId.equals(tagId),
        ))
        .go();
  }

  /// Returns the total number of Tags.
  Future<int> countAll() async {
    final result = await attachedDatabase
        .customSelect(
          'SELECT COUNT(*) AS tag_count FROM tags',
          readsFrom: {attachedDatabase.tags},
        )
        .getSingle();

    return result.read<int>('tag_count');
  }
}
