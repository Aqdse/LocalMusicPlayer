import '../models/tag_record.dart';
import '../models/track_record.dart';

abstract interface class TagRepository {
  Future<void> createTag({
    required String tagId,
    required String name,
    required String normalizedName,
    String? color,
    required int createdAt,
    required int updatedAt,
  });

  Future<TagRecord?> getById(String tagId);

  Future<List<TagRecord>> getByIds(List<String> tagIds);

  Future<TagRecord?> getByNormalizedName(String normalizedName);

  Future<List<TagRecord>> getAll();

  Future<bool> updateTag({
    required String tagId,
    required String name,
    required String normalizedName,
    required String? color,
    required int updatedAt,
  });

  Future<bool> deleteTag(String tagId);

  Future<void> addTagToTrack({
    required String trackId,
    required String tagId,
    required int assignedAt,
  });

  Future<List<TagRecord>> getTagsForTrack(String trackId);

  Future<List<TrackRecord>> getTracksForTag(String tagId);

  Future<bool> removeTagFromTrack({
    required String trackId,
    required String tagId,
  });

  Future<int> countAll();
}
