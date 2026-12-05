import '../contracts/tag_repository.dart';
import '../daos/tags_dao.dart';
import '../database.dart';
import '../models/tag_record.dart';
import '../models/track_record.dart';

class DriftTagRepository implements TagRepository {
  DriftTagRepository(this._tagsDao);

  final TagsDao _tagsDao;

  @override
  Future<void> createTag({
    required String tagId,
    required String name,
    required String normalizedName,
    String? color,
    required int createdAt,
    required int updatedAt,
  }) async {
    await _tagsDao.createTag(
      tagId: tagId,
      name: name,
      normalizedName: normalizedName,
      color: color,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  Future<TagRecord?> getById(String tagId) async {
    final tag = await _tagsDao.getById(tagId);
    return tag == null ? null : _toTagRecord(tag);
  }

  @override
  Future<List<TagRecord>> getByIds(List<String> tagIds) async {
    final tags = await _tagsDao.getByIds(tagIds);
    return tags.map(_toTagRecord).toList(growable: false);
  }

  @override
  Future<TagRecord?> getByNormalizedName(String normalizedName) async {
    final tag = await _tagsDao.getByNormalizedName(normalizedName);
    return tag == null ? null : _toTagRecord(tag);
  }

  @override
  Future<List<TagRecord>> getAll() async {
    final tags = await _tagsDao.getAll();
    return tags.map(_toTagRecord).toList(growable: false);
  }

  @override
  Future<bool> updateTag({
    required String tagId,
    required String name,
    required String normalizedName,
    required String? color,
    required int updatedAt,
  }) async {
    final updatedRows = await _tagsDao.updateTag(
      tagId: tagId,
      name: name,
      normalizedName: normalizedName,
      color: color,
      updatedAt: updatedAt,
    );

    return updatedRows > 0;
  }

  @override
  Future<bool> deleteTag(String tagId) async {
    final deletedRows = await _tagsDao.deleteTag(tagId);
    return deletedRows > 0;
  }

  @override
  Future<void> addTagToTrack({
    required String trackId,
    required String tagId,
    required int assignedAt,
  }) async {
    await _tagsDao.addTagToTrack(
      trackId: trackId,
      tagId: tagId,
      assignedAt: assignedAt,
    );
  }

  @override
  Future<List<TagRecord>> getTagsForTrack(String trackId) async {
    final tags = await _tagsDao.getTagsForTrack(trackId);
    return tags.map(_toTagRecord).toList(growable: false);
  }

  @override
  Future<List<TrackRecord>> getTracksForTag(String tagId) async {
    final tracks = await _tagsDao.getTracksForTag(tagId);
    return tracks.map(_toTrackRecord).toList(growable: false);
  }

  @override
  Future<bool> removeTagFromTrack({
    required String trackId,
    required String tagId,
  }) async {
    final deletedRows = await _tagsDao.removeTagFromTrack(
      trackId: trackId,
      tagId: tagId,
    );

    return deletedRows > 0;
  }

  @override
  Future<int> countAll() => _tagsDao.countAll();

  TagRecord _toTagRecord(Tag tag) {
    return TagRecord(
      tagId: tag.tagId,
      name: tag.name,
      normalizedName: tag.normalizedName,
      color: tag.color,
      createdAt: tag.createdAt,
      updatedAt: tag.updatedAt,
    );
  }

  TrackRecord _toTrackRecord(Track track) {
    return TrackRecord(
      trackId: track.trackId,
      createdAt: track.createdAt,
      updatedAt: track.updatedAt,
      status: switch (track.recordStatus) {
        'active' => TrackRecordStatus.active,
        'merged' => TrackRecordStatus.merged,
        'archived' => TrackRecordStatus.archived,
        _ => throw StateError('Unknown Track status: ${track.recordStatus}'),
      },
    );
  }
}
