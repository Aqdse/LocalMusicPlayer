import 'package:drift/drift.dart';

import '../database.dart';

class TrackMetadataDao extends DatabaseAccessor<AppDatabase> {
  TrackMetadataDao(super.attachedDatabase);

  /// Returns metadata for a Track, or null if no metadata record exists.
  Future<TrackMetadataData?> getByTrackId(String trackId) {
    return (attachedDatabase.select(
      attachedDatabase.trackMetadata,
    )..where((metadata) => metadata.trackId.equals(trackId))).getSingleOrNull();
  }

  /// Returns metadata records for the supplied Tracks in one query.
  ///
  /// Tracks without metadata records are omitted.
  /// Returns an empty list without querying the database when [trackIds]
  /// is empty.
  Future<List<TrackMetadataData>> getByTrackIds(List<String> trackIds) {
    if (trackIds.isEmpty) {
      return Future.value(const []);
    }

    return (attachedDatabase.select(
      attachedDatabase.trackMetadata,
    )..where((metadata) => metadata.trackId.isIn(trackIds))).get();
  }

  /// Replaces the complete user-managed metadata snapshot for a Track.
  ///
  /// Non-null values are marked as user-originated.
  /// Null values clear the corresponding field and its provenance.
  ///
  /// Embedded metadata cannot overwrite these values unless the user
  /// explicitly replaces them through this method.
  Future<int> replaceUserMetadata({
    required String trackId,
    required int updatedAt,
    String? title,
    int? year,
    String? genre,
    String? comment,
    String? artworkAssetId,
  }) {
    return attachedDatabase
        .into(attachedDatabase.trackMetadata)
        .insertOnConflictUpdate(
          TrackMetadataCompanion.insert(
            trackId: trackId,
            title: Value(title),
            titleOrigin: Value(title == null ? null : 'user'),
            titleSourceAudioFileId: const Value(null),
            year: Value(year),
            yearOrigin: Value(year == null ? null : 'user'),
            yearSourceAudioFileId: const Value(null),
            genre: Value(genre),
            genreOrigin: Value(genre == null ? null : 'user'),
            genreSourceAudioFileId: const Value(null),
            comment: Value(comment),
            commentOrigin: Value(comment == null ? null : 'user'),
            commentSourceAudioFileId: const Value(null),
            artworkAssetId: Value(artworkAssetId),
            artworkOrigin: Value(artworkAssetId == null ? null : 'user'),
            artworkSourceAudioFileId: const Value(null),
            updatedAt: updatedAt,
          ),
        );
  }

  /// Applies a complete embedded metadata snapshot from an Audio File.
  ///
  /// The Audio File must already belong to the supplied Track.
  ///
  /// Existing user-originated values are preserved independently
  /// for each field. Other fields are replaced by the new snapshot.
  /// Missing embedded values clear previous embedded values.
  ///
  /// Returns the inserted or updated row ID.
  Future<int> applyEmbeddedMetadata({
    required String trackId,
    required String sourceAudioFileId,
    required int updatedAt,
    String? title,
    int? year,
    String? genre,
    String? comment,
    String? artworkAssetId,
  }) {
    return attachedDatabase.transaction(() async {
      final audioFile =
          await (attachedDatabase.select(attachedDatabase.audioFiles)
                ..where((file) => file.audioFileId.equals(sourceAudioFileId)))
              .getSingleOrNull();

      if (audioFile == null || audioFile.trackId != trackId) {
        throw ArgumentError.value(
          sourceAudioFileId,
          'sourceAudioFileId',
          'The Audio File must exist and belong to the supplied Track.',
        );
      }

      final current = await getByTrackId(trackId);

      final resolvedTitle = current?.titleOrigin == 'user'
          ? current!.title
          : title;
      final resolvedTitleOrigin = current?.titleOrigin == 'user'
          ? 'user'
          : (title == null ? null : 'embedded');
      final resolvedTitleSource = current?.titleOrigin == 'user'
          ? current!.titleSourceAudioFileId
          : (title == null ? null : sourceAudioFileId);

      final resolvedYear = current?.yearOrigin == 'user' ? current!.year : year;
      final resolvedYearOrigin = current?.yearOrigin == 'user'
          ? 'user'
          : (year == null ? null : 'embedded');
      final resolvedYearSource = current?.yearOrigin == 'user'
          ? current!.yearSourceAudioFileId
          : (year == null ? null : sourceAudioFileId);

      final resolvedGenre = current?.genreOrigin == 'user'
          ? current!.genre
          : genre;
      final resolvedGenreOrigin = current?.genreOrigin == 'user'
          ? 'user'
          : (genre == null ? null : 'embedded');
      final resolvedGenreSource = current?.genreOrigin == 'user'
          ? current!.genreSourceAudioFileId
          : (genre == null ? null : sourceAudioFileId);

      final resolvedComment = current?.commentOrigin == 'user'
          ? current!.comment
          : comment;
      final resolvedCommentOrigin = current?.commentOrigin == 'user'
          ? 'user'
          : (comment == null ? null : 'embedded');
      final resolvedCommentSource = current?.commentOrigin == 'user'
          ? current!.commentSourceAudioFileId
          : (comment == null ? null : sourceAudioFileId);

      final resolvedArtwork = current?.artworkOrigin == 'user'
          ? current!.artworkAssetId
          : artworkAssetId;
      final resolvedArtworkOrigin = current?.artworkOrigin == 'user'
          ? 'user'
          : (artworkAssetId == null ? null : 'embedded');
      final resolvedArtworkSource = current?.artworkOrigin == 'user'
          ? current!.artworkSourceAudioFileId
          : (artworkAssetId == null ? null : sourceAudioFileId);

      return attachedDatabase
          .into(attachedDatabase.trackMetadata)
          .insertOnConflictUpdate(
            TrackMetadataCompanion.insert(
              trackId: trackId,
              title: Value(resolvedTitle),
              titleOrigin: Value(resolvedTitleOrigin),
              titleSourceAudioFileId: Value(resolvedTitleSource),
              year: Value(resolvedYear),
              yearOrigin: Value(resolvedYearOrigin),
              yearSourceAudioFileId: Value(resolvedYearSource),
              genre: Value(resolvedGenre),
              genreOrigin: Value(resolvedGenreOrigin),
              genreSourceAudioFileId: Value(resolvedGenreSource),
              comment: Value(resolvedComment),
              commentOrigin: Value(resolvedCommentOrigin),
              commentSourceAudioFileId: Value(resolvedCommentSource),
              artworkAssetId: Value(resolvedArtwork),
              artworkOrigin: Value(resolvedArtworkOrigin),
              artworkSourceAudioFileId: Value(resolvedArtworkSource),
              updatedAt: updatedAt,
            ),
          );
    });
  }
}
