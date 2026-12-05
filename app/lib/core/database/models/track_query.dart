import 'track_record.dart';

enum TrackSortField { title, year, createdAt, updatedAt }

class TrackQuery {
  const TrackQuery({
    this.searchText,
    this.status = TrackRecordStatus.active,
    this.artistId,
    this.albumId,
    this.tagId,
    this.sourceId,
    this.sortField = TrackSortField.title,
    this.descending = false,
    this.pageSize = 50,
    this.offset = 0,
  });

  final String? searchText;
  final TrackRecordStatus? status;

  final String? artistId;
  final String? albumId;
  final String? tagId;
  final String? sourceId;

  final TrackSortField sortField;
  final bool descending;

  final int pageSize;
  final int offset;
}
