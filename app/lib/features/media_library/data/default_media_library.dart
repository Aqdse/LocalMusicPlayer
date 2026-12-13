import '../../../core/database/contracts/album_repository.dart';
import '../../../core/database/contracts/artist_repository.dart';
import '../../../core/database/contracts/audio_file_location_repository.dart';
import '../../../core/database/contracts/audio_file_metadata_repository.dart';
import '../../../core/database/contracts/audio_file_repository.dart';
import '../../../core/database/contracts/tag_repository.dart';
import '../../../core/database/contracts/track_metadata_repository.dart';
import '../../../core/database/contracts/track_repository.dart';
import '../../../core/database/models/audio_file_location_record.dart';
import '../../../core/database/models/audio_file_metadata_record.dart';
import '../../../core/database/models/audio_file_record.dart';
import '../../../core/database/models/track_metadata_record.dart';
import '../../../core/database/models/track_query.dart';
import '../../../core/database/models/track_record.dart';
import '../domain/media_library.dart';
import '../domain/media_library_models.dart';

class DefaultMediaLibrary implements MediaLibrary {
  DefaultMediaLibrary({
    required this._trackRepository,
    required this._trackMetadataRepository,
    required this._audioFileRepository,
    required this._audioFileLocationRepository,
    required this._audioFileMetadataRepository,
    required this._artistRepository,
    required this._albumRepository,
    required this._tagRepository,
  });

  final TrackRepository _trackRepository;
  final TrackMetadataRepository _trackMetadataRepository;
  final AudioFileRepository _audioFileRepository;
  final AudioFileLocationRepository _audioFileLocationRepository;
  final AudioFileMetadataRepository _audioFileMetadataRepository;
  final ArtistRepository _artistRepository;
  final AlbumRepository _albumRepository;
  final TagRepository _tagRepository;

  @override
  Future<MediaLibraryTrackPage> getTracks(MediaLibraryTrackQuery query) async {
    final page = await _trackRepository.getPage(
      TrackQuery(
        searchText: query.searchText,
        status: _toRecordStatus(query.status),
        artistId: query.artistId,
        albumId: query.albumId,
        tagId: query.tagId,
        sourceId: query.sourceId,
        sortField: _toRecordSortField(query.sortField),
        descending: query.descending,
        pageSize: query.pageSize,
        offset: query.offset,
      ),
    );

    if (page.tracks.isEmpty) {
      return MediaLibraryTrackPage(
        tracks: const [],
        totalCount: page.totalCount,
      );
    }

    final trackIds = page.tracks.map((track) => track.trackId).toList();
    final metadataRecords = await _trackMetadataRepository.getByTrackIds(
      trackIds,
    );
    final metadataByTrackId = {
      for (final metadata in metadataRecords) metadata.trackId: metadata,
    };

    final tracks = page.tracks
        .map((record) => _mapTrack(record, metadataByTrackId[record.trackId]))
        .toList(growable: false);

    return MediaLibraryTrackPage(tracks: tracks, totalCount: page.totalCount);
  }

  @override
  Future<MediaLibraryTrack?> getTrack(String trackId) async {
    final record = await _trackRepository.getById(trackId);

    if (record == null) {
      return null;
    }

    final metadata = await _trackMetadataRepository.getByTrackId(trackId);
    return _mapTrack(record, metadata);
  }

  MediaLibraryTrack _mapTrack(
    TrackRecord record,
    TrackMetadataRecord? metadata,
  ) {
    return MediaLibraryTrack(
      trackId: record.trackId,
      status: _mapTrackStatus(record.status),
      createdAt: record.createdAt,
      updatedAt: record.updatedAt,
      title: metadata?.title,
      titleOrigin: _mapMetadataOrigin(metadata?.titleOrigin),
      year: metadata?.year,
      yearOrigin: _mapMetadataOrigin(metadata?.yearOrigin),
      genre: metadata?.genre,
      genreOrigin: _mapMetadataOrigin(metadata?.genreOrigin),
      comment: metadata?.comment,
      artworkAssetId: metadata?.artworkAssetId,
    );
  }

  @override
  Future<List<MediaLibraryTrackArtist>> getTrackArtists(String trackId) async {
    final links = await _trackRepository.getArtistsForTrack(trackId);

    if (links.isEmpty) {
      return const [];
    }

    final artistIds = links.map((link) => link.artistId).toSet().toList();
    final artists = await _artistRepository.getByIds(artistIds);
    final artistsById = {for (final artist in artists) artist.artistId: artist};

    return links
        .map(
          (link) => MediaLibraryTrackArtist(
            artistId: link.artistId,
            name: artistsById[link.artistId]?.name,
            role: link.role,
            position: link.position,
            origin: link.origin,
            sourceAudioFileId: link.sourceAudioFileId,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<MediaLibraryTrackAlbum>> getTrackAlbums(String trackId) async {
    final links = await _trackRepository.getAlbumsForTrack(trackId);

    if (links.isEmpty) {
      return const [];
    }

    final albumIds = links.map((link) => link.albumId).toSet().toList();
    final albums = await _albumRepository.getByIds(albumIds);
    final albumsById = {for (final album in albums) album.albumId: album};

    return links
        .map(
          (link) => MediaLibraryTrackAlbum(
            trackAlbumId: link.trackAlbumId,
            albumId: link.albumId,
            title: albumsById[link.albumId]?.title,
            discNumber: link.discNumber,
            trackNumber: link.trackNumber,
            origin: link.origin,
            sourceAudioFileId: link.sourceAudioFileId,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<MediaLibraryTag>> getTrackTags(String trackId) async {
    final tags = await _tagRepository.getTagsForTrack(trackId);

    return tags
        .map(
          (tag) => MediaLibraryTag(
            tagId: tag.tagId,
            name: tag.name,
            color: tag.color,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<MediaLibraryAudioFile?> getAudioFile(String audioFileId) async {
    final record = await _audioFileRepository.getById(audioFileId);

    if (record == null) {
      return null;
    }

    final location = await _audioFileLocationRepository.getCurrentLocation(
      audioFileId,
    );
    final metadata = await _audioFileMetadataRepository.getByAudioFileId(
      audioFileId,
    );

    return _mapAudioFile(record, location, metadata);
  }

  @override
  Future<List<MediaLibraryAudioFile>> getAudioFilesForTrack(
    String trackId,
  ) async {
    final records = await _audioFileRepository.getForTrack(trackId);

    if (records.isEmpty) {
      return const [];
    }

    final audioFileIds = records.map((record) => record.audioFileId).toList();

    final locations = await _audioFileLocationRepository.getCurrentLocations(
      audioFileIds,
    );
    final metadataRecords = await _audioFileMetadataRepository
        .getByAudioFileIds(audioFileIds);

    final locationsByAudioFileId = {
      for (final location in locations) location.audioFileId: location,
    };
    final metadataByAudioFileId = {
      for (final metadata in metadataRecords) metadata.audioFileId: metadata,
    };

    return records
        .map(
          (record) => _mapAudioFile(
            record,
            locationsByAudioFileId[record.audioFileId],
            metadataByAudioFileId[record.audioFileId],
          ),
        )
        .toList(growable: false);
  }

  MediaLibraryAudioFile _mapAudioFile(
    AudioFileRecord record,
    AudioFileLocationRecord? location,
    AudioFileMetadataRecord? metadata,
  ) {
    return MediaLibraryAudioFile(
      audioFileId: record.audioFileId,
      trackId: record.trackId,
      currentLocationLocator: location?.locationUri,
      currentNormalizedLocationLocator: location?.normalizedUri,
      fileSize: record.fileSize,
      modifiedAt: record.modifiedAt,
      format: record.format,
      codec: record.codec,
      durationMs: record.durationMs,
      bitrate: record.bitrate,
      sampleRate: record.sampleRate,
      channels: record.channels,
      bitDepth: record.bitDepth,
      embeddedTitle: metadata?.title,
      embeddedArtist: metadata?.artist,
      embeddedAlbum: metadata?.album,
      embeddedTrackNumber: metadata?.trackNumber,
      embeddedYear: metadata?.year,
      createdAt: record.createdAt,
      updatedAt: record.updatedAt,
    );
  }

  MediaLibraryTrackStatus _mapTrackStatus(TrackRecordStatus status) {
    switch (status) {
      case TrackRecordStatus.active:
        return MediaLibraryTrackStatus.active;
      case TrackRecordStatus.archived:
        return MediaLibraryTrackStatus.archived;
      case TrackRecordStatus.merged:
        return MediaLibraryTrackStatus.merged;
    }
  }

  TrackRecordStatus? _toRecordStatus(MediaLibraryTrackStatus status) {
    switch (status) {
      case MediaLibraryTrackStatus.active:
        return TrackRecordStatus.active;
      case MediaLibraryTrackStatus.archived:
        return TrackRecordStatus.archived;
      case MediaLibraryTrackStatus.merged:
        return TrackRecordStatus.merged;
      case MediaLibraryTrackStatus.all:
        return null;
    }
  }

  TrackSortField _toRecordSortField(MediaLibraryTrackSortField field) {
    switch (field) {
      case MediaLibraryTrackSortField.title:
        return TrackSortField.title;
      case MediaLibraryTrackSortField.year:
        return TrackSortField.year;
      case MediaLibraryTrackSortField.createdAt:
        return TrackSortField.createdAt;
      case MediaLibraryTrackSortField.updatedAt:
        return TrackSortField.updatedAt;
    }
  }

  MediaLibraryMetadataOrigin? _mapMetadataOrigin(MetadataOrigin? origin) {
    switch (origin) {
      case MetadataOrigin.user:
        return MediaLibraryMetadataOrigin.user;
      case MetadataOrigin.embedded:
        return MediaLibraryMetadataOrigin.embedded;
      case null:
        return null;
    }
  }
}
