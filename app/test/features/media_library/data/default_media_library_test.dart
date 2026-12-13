import 'package:flutter_test/flutter_test.dart';

import 'package:local_music_player/core/database/contracts/album_repository.dart';
import 'package:local_music_player/core/database/contracts/artist_repository.dart';
import 'package:local_music_player/core/database/contracts/audio_file_location_repository.dart';
import 'package:local_music_player/core/database/contracts/audio_file_metadata_repository.dart';
import 'package:local_music_player/core/database/contracts/audio_file_repository.dart';
import 'package:local_music_player/core/database/contracts/tag_repository.dart';
import 'package:local_music_player/core/database/contracts/track_metadata_repository.dart';
import 'package:local_music_player/core/database/contracts/track_repository.dart';
import 'package:local_music_player/core/database/models/album_record.dart';
import 'package:local_music_player/core/database/models/artist_record.dart';
import 'package:local_music_player/core/database/models/audio_file_location_record.dart';
import 'package:local_music_player/core/database/models/audio_file_metadata_record.dart';
import 'package:local_music_player/core/database/models/audio_file_record.dart';
import 'package:local_music_player/core/database/models/tag_record.dart';
import 'package:local_music_player/core/database/models/track_album_record.dart';
import 'package:local_music_player/core/database/models/track_artist_record.dart';
import 'package:local_music_player/core/database/models/track_metadata_record.dart';
import 'package:local_music_player/core/database/models/track_page_record.dart';
import 'package:local_music_player/core/database/models/track_query.dart';
import 'package:local_music_player/core/database/models/track_record.dart';
import 'package:local_music_player/features/media_library/data/default_media_library.dart';
import 'package:local_music_player/features/media_library/domain/media_library_models.dart';

void main() {
  group('DefaultMediaLibrary', () {
    test('getTracks maps records and forwards query parameters', () async {
      final harness = _Harness();

      harness.trackRepository.page = TrackPageRecord(
        tracks: [
          _track(trackId: 'track-1', status: TrackRecordStatus.archived),
        ],
        totalCount: 12,
      );

      harness.trackMetadataRepository.records['track-1'] = _trackMetadata(
        trackId: 'track-1',
        title: 'Example Track',
        titleOrigin: MetadataOrigin.user,
        year: 2024,
        yearOrigin: MetadataOrigin.embedded,
        genre: 'Electronic',
        genreOrigin: MetadataOrigin.user,
      );

      final result = await harness.library.getTracks(
        const MediaLibraryTrackQuery(
          searchText: 'Example',
          status: MediaLibraryTrackStatus.archived,
          artistId: 'artist-1',
          albumId: 'album-1',
          tagId: 'tag-1',
          sourceId: 'source-1',
          sortField: MediaLibraryTrackSortField.updatedAt,
          descending: true,
          pageSize: 20,
          offset: 10,
        ),
      );

      expect(result.totalCount, 12);
      expect(result.tracks, hasLength(1));

      final track = result.tracks.single;
      expect(track.trackId, 'track-1');
      expect(track.status, MediaLibraryTrackStatus.archived);
      expect(track.title, 'Example Track');
      expect(track.titleOrigin, MediaLibraryMetadataOrigin.user);
      expect(track.year, 2024);
      expect(track.yearOrigin, MediaLibraryMetadataOrigin.embedded);
      expect(track.genre, 'Electronic');
      expect(track.genreOrigin, MediaLibraryMetadataOrigin.user);

      final forwardedQuery = harness.trackRepository.lastQuery!;
      expect(forwardedQuery.searchText, 'Example');
      expect(forwardedQuery.status, TrackRecordStatus.archived);
      expect(forwardedQuery.artistId, 'artist-1');
      expect(forwardedQuery.albumId, 'album-1');
      expect(forwardedQuery.tagId, 'tag-1');
      expect(forwardedQuery.sourceId, 'source-1');
      expect(forwardedQuery.sortField, TrackSortField.updatedAt);
      expect(forwardedQuery.descending, isTrue);
      expect(forwardedQuery.pageSize, 20);
      expect(forwardedQuery.offset, 10);

      expect(harness.trackMetadataRepository.requestedBatches, [
        ['track-1'],
      ]);
      expect(harness.trackMetadataRepository.singleReadCount, 0);
    });

    test(
      'getTracks loads metadata in one batch and preserves track order',
      () async {
        final harness = _Harness();

        harness.trackRepository.page = TrackPageRecord(
          tracks: [
            _track(trackId: 'track-2', status: TrackRecordStatus.active),
            _track(trackId: 'track-1', status: TrackRecordStatus.active),
            _track(trackId: 'track-3', status: TrackRecordStatus.archived),
          ],
          totalCount: 3,
        );

        harness.trackMetadataRepository.records['track-1'] = _trackMetadata(
          trackId: 'track-1',
          title: 'First',
        );
        harness.trackMetadataRepository.records['track-2'] = _trackMetadata(
          trackId: 'track-2',
          title: 'Second',
        );

        final result = await harness.library.getTracks(
          const MediaLibraryTrackQuery(),
        );

        expect(result.tracks.map((track) => track.trackId).toList(), [
          'track-2',
          'track-1',
          'track-3',
        ]);
        expect(result.tracks.map((track) => track.title).toList(), [
          'Second',
          'First',
          null,
        ]);
        expect(harness.trackMetadataRepository.requestedBatches, [
          ['track-2', 'track-1', 'track-3'],
        ]);
        expect(harness.trackMetadataRepository.singleReadCount, 0);
      },
    );

    test('getTracks does not request metadata for an empty page', () async {
      final harness = _Harness();

      harness.trackRepository.page = const TrackPageRecord(
        tracks: [],
        totalCount: 0,
      );

      final result = await harness.library.getTracks(
        const MediaLibraryTrackQuery(),
      );

      expect(result.tracks, isEmpty);
      expect(harness.trackMetadataRepository.requestedBatches, isEmpty);
    });

    test('getTrack returns null when Track does not exist', () async {
      final harness = _Harness();

      final result = await harness.library.getTrack('missing-track');

      expect(result, isNull);
    });

    test('getTrack maps an existing Track and its metadata', () async {
      final harness = _Harness();

      harness.trackRepository.track = _track(
        trackId: 'track-1',
        status: TrackRecordStatus.active,
      );

      harness.trackMetadataRepository.records['track-1'] = _trackMetadata(
        trackId: 'track-1',
        title: 'Track Title',
        titleOrigin: MetadataOrigin.embedded,
      );

      final result = await harness.library.getTrack('track-1');

      expect(result, isNotNull);
      expect(result!.trackId, 'track-1');
      expect(result.status, MediaLibraryTrackStatus.active);
      expect(result.title, 'Track Title');
      expect(result.titleOrigin, MediaLibraryMetadataOrigin.embedded);
      expect(harness.trackMetadataRepository.singleReadCount, 1);
      expect(harness.trackMetadataRepository.requestedBatches, isEmpty);
    });

    test(
      'getTrackArtists preserves relationship order and properties',
      () async {
        final harness = _Harness();

        harness.trackRepository.artists = [
          const TrackArtistRecord(
            trackId: 'track-1',
            artistId: 'artist-2',
            role: 'featured',
            position: 1,
            origin: 'embedded',
            sourceAudioFileId: 'audio-1',
          ),
          const TrackArtistRecord(
            trackId: 'track-1',
            artistId: 'artist-1',
            role: 'main',
            position: 0,
            origin: 'user',
            sourceAudioFileId: null,
          ),
        ];

        harness.artistRepository.records = [
          _artist('artist-1', 'Artist One'),
          _artist('artist-2', 'Artist Two'),
        ];

        final result = await harness.library.getTrackArtists('track-1');

        expect(result, hasLength(2));

        expect(result[0].artistId, 'artist-2');
        expect(result[0].name, 'Artist Two');
        expect(result[0].role, 'featured');
        expect(result[0].position, 1);
        expect(result[0].origin, 'embedded');
        expect(result[0].sourceAudioFileId, 'audio-1');

        expect(result[1].artistId, 'artist-1');
        expect(result[1].name, 'Artist One');
        expect(result[1].role, 'main');
        expect(result[1].position, 0);
        expect(result[1].origin, 'user');
        expect(result[1].sourceAudioFileId, isNull);

        expect(
          harness.artistRepository.requestedIds,
          containsAll(['artist-1', 'artist-2']),
        );
      },
    );

    test(
      'getTrackAlbums preserves repeated album occurrences and order',
      () async {
        final harness = _Harness();

        harness.trackRepository.albums = [
          const TrackAlbumRecord(
            trackAlbumId: 'occurrence-1',
            trackId: 'track-1',
            albumId: 'album-1',
            discNumber: 1,
            trackNumber: 3,
            origin: 'embedded',
            sourceAudioFileId: 'audio-1',
          ),
          const TrackAlbumRecord(
            trackAlbumId: 'occurrence-2',
            trackId: 'track-1',
            albumId: 'album-1',
            discNumber: 2,
            trackNumber: 1,
            origin: 'user',
            sourceAudioFileId: null,
          ),
        ];

        harness.albumRepository.records = [
          _album('album-1', 'Example Album'),
          _album('album-2', 'Unrelated Album'),
        ];

        final result = await harness.library.getTrackAlbums('track-1');

        expect(result, hasLength(2));

        expect(result[0].trackAlbumId, 'occurrence-1');
        expect(result[0].albumId, 'album-1');
        expect(result[0].title, 'Example Album');
        expect(result[0].discNumber, 1);
        expect(result[0].trackNumber, 3);
        expect(result[0].origin, 'embedded');
        expect(result[0].sourceAudioFileId, 'audio-1');

        expect(result[1].trackAlbumId, 'occurrence-2');
        expect(result[1].albumId, 'album-1');
        expect(result[1].title, 'Example Album');
        expect(result[1].discNumber, 2);
        expect(result[1].trackNumber, 1);
        expect(result[1].origin, 'user');
        expect(result[1].sourceAudioFileId, isNull);

        expect(harness.albumRepository.requestedIds, ['album-1']);
        expect(harness.albumRepository.getAllCallCount, 0);
      },
    );

    test(
      'getTrackAlbums does not request Albums when Track has no links',
      () async {
        final harness = _Harness();

        final result = await harness.library.getTrackAlbums('track-1');

        expect(result, isEmpty);
        expect(harness.albumRepository.requestedIds, isEmpty);
        expect(harness.albumRepository.getAllCallCount, 0);
      },
    );

    test('getTrackTags maps user tags', () async {
      final harness = _Harness();

      harness.tagRepository.records = [
        _tag('tag-1', 'Workout', '#FF0000'),
        _tag('tag-2', 'Relax', null),
      ];

      final result = await harness.library.getTrackTags('track-1');

      expect(result, hasLength(2));

      expect(result[0].tagId, 'tag-1');
      expect(result[0].name, 'Workout');
      expect(result[0].color, '#FF0000');

      expect(result[1].tagId, 'tag-2');
      expect(result[1].name, 'Relax');
      expect(result[1].color, isNull);
    });

    test(
      'getAudioFile maps technical properties, location and metadata',
      () async {
        final harness = _Harness();

        harness.audioFileRepository.record = _audioFile(
          audioFileId: 'audio-1',
          trackId: 'track-1',
        );

        harness.audioFileLocationRepository.records['audio-1'] =
            const AudioFileLocationRecord(
              locationId: 'location-1',
              audioFileId: 'audio-1',
              locationUri: 'file:///music/example.flac',
              normalizedUri: 'file:///music/example.flac',
              status: AudioFileLocationStatus.current,
              validFrom: 100,
              validTo: null,
            );

        harness.audioFileMetadataRepository.records['audio-1'] =
            const AudioFileMetadataRecord(
              audioFileId: 'audio-1',
              title: 'Embedded Title',
              artist: 'Embedded Artist',
              album: 'Embedded Album',
              trackNumber: 7,
              trackTotal: 12,
              year: 2025,
              artworkAssetId: null,
              coverMimeType: null,
              coverType: null,
              extraMetadataJson: null,
              readAt: 200,
            );

        final result = await harness.library.getAudioFile('audio-1');

        expect(result, isNotNull);
        expect(result!.audioFileId, 'audio-1');
        expect(result.trackId, 'track-1');
        expect(result.currentLocationLocator, 'file:///music/example.flac');
        expect(
          result.currentNormalizedLocationLocator,
          'file:///music/example.flac',
        );

        expect(result.fileSize, 12000000);
        expect(result.modifiedAt, 150);
        expect(result.format, 'flac');
        expect(result.codec, 'FLAC');
        expect(result.durationMs, 240000);
        expect(result.bitrate, 800000);
        expect(result.sampleRate, 96000);
        expect(result.channels, 2);
        expect(result.bitDepth, 24);

        expect(result.embeddedTitle, 'Embedded Title');
        expect(result.embeddedArtist, 'Embedded Artist');
        expect(result.embeddedAlbum, 'Embedded Album');
        expect(result.embeddedTrackNumber, 7);
        expect(result.embeddedYear, 2025);
        expect(result.createdAt, 100);
        expect(result.updatedAt, 200);

        expect(harness.audioFileLocationRepository.singleReadCount, 1);
        expect(harness.audioFileMetadataRepository.singleReadCount, 1);
      },
    );

    test('getAudioFile returns null when Audio File does not exist', () async {
      final harness = _Harness();

      final result = await harness.library.getAudioFile('missing-audio');

      expect(result, isNull);
    });

    test('getAudioFilesForTrack loads related data in batches and preserves '
        'file order', () async {
      final harness = _Harness();

      harness.audioFileRepository.records = [
        _audioFile(audioFileId: 'audio-2', trackId: 'track-1'),
        _audioFile(audioFileId: 'audio-1', trackId: 'track-1'),
        _audioFile(audioFileId: 'audio-3', trackId: 'track-1'),
      ];

      harness.audioFileLocationRepository.records['audio-1'] = _location(
        'audio-1',
        'file:///music/one.flac',
      );
      harness.audioFileLocationRepository.records['audio-2'] = _location(
        'audio-2',
        'file:///music/two.flac',
      );

      harness.audioFileMetadataRepository.records['audio-1'] = _audioMetadata(
        'audio-1',
        title: 'One',
      );
      harness.audioFileMetadataRepository.records['audio-2'] = _audioMetadata(
        'audio-2',
        title: 'Two',
      );

      final result = await harness.library.getAudioFilesForTrack('track-1');

      expect(result.map((file) => file.audioFileId).toList(), [
        'audio-2',
        'audio-1',
        'audio-3',
      ]);
      expect(result.map((file) => file.currentLocationLocator).toList(), [
        'file:///music/two.flac',
        'file:///music/one.flac',
        null,
      ]);
      expect(result.map((file) => file.embeddedTitle).toList(), [
        'Two',
        'One',
        null,
      ]);

      expect(harness.audioFileLocationRepository.requestedBatches, [
        ['audio-2', 'audio-1', 'audio-3'],
      ]);
      expect(harness.audioFileMetadataRepository.requestedBatches, [
        ['audio-2', 'audio-1', 'audio-3'],
      ]);

      expect(harness.audioFileLocationRepository.singleReadCount, 0);
      expect(harness.audioFileMetadataRepository.singleReadCount, 0);
    });

    test(
      'getAudioFilesForTrack does not request related data for empty list',
      () async {
        final harness = _Harness();

        final result = await harness.library.getAudioFilesForTrack('track-1');

        expect(result, isEmpty);
        expect(harness.audioFileLocationRepository.requestedBatches, isEmpty);
        expect(harness.audioFileMetadataRepository.requestedBatches, isEmpty);
      },
    );
  });
}

class _Harness {
  final trackRepository = _FakeTrackRepository();
  final trackMetadataRepository = _FakeTrackMetadataRepository();
  final audioFileRepository = _FakeAudioFileRepository();
  final audioFileLocationRepository = _FakeAudioFileLocationRepository();
  final audioFileMetadataRepository = _FakeAudioFileMetadataRepository();
  final artistRepository = _FakeArtistRepository();
  final albumRepository = _FakeAlbumRepository();
  final tagRepository = _FakeTagRepository();

  late final library = DefaultMediaLibrary(
    trackRepository: trackRepository,
    trackMetadataRepository: trackMetadataRepository,
    audioFileRepository: audioFileRepository,
    audioFileLocationRepository: audioFileLocationRepository,
    audioFileMetadataRepository: audioFileMetadataRepository,
    artistRepository: artistRepository,
    albumRepository: albumRepository,
    tagRepository: tagRepository,
  );
}

class _FakeTrackRepository implements TrackRepository {
  TrackPageRecord page = const TrackPageRecord(tracks: [], totalCount: 0);

  TrackRecord? track;
  TrackQuery? lastQuery;
  List<TrackArtistRecord> artists = [];
  List<TrackAlbumRecord> albums = [];

  @override
  Future<TrackPageRecord> getPage(TrackQuery query) async {
    lastQuery = query;
    return page;
  }

  @override
  Future<TrackRecord?> getById(String trackId) async => track;

  @override
  Future<List<TrackArtistRecord>> getArtistsForTrack(String trackId) async =>
      artists;

  @override
  Future<List<TrackAlbumRecord>> getAlbumsForTrack(String trackId) async =>
      albums;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTrackMetadataRepository implements TrackMetadataRepository {
  final Map<String, TrackMetadataRecord> records = {};
  final List<List<String>> requestedBatches = [];
  int singleReadCount = 0;

  @override
  Future<TrackMetadataRecord?> getByTrackId(String trackId) async {
    singleReadCount++;
    return records[trackId];
  }

  @override
  Future<List<TrackMetadataRecord>> getByTrackIds(List<String> trackIds) async {
    requestedBatches.add(List<String>.of(trackIds));
    return trackIds
        .where(records.containsKey)
        .map((trackId) => records[trackId]!)
        .toList(growable: false);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAudioFileRepository implements AudioFileRepository {
  AudioFileRecord? record;
  List<AudioFileRecord> records = [];

  @override
  Future<AudioFileRecord?> getById(String audioFileId) async => record;

  @override
  Future<List<AudioFileRecord>> getForTrack(String trackId) async => records;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAudioFileLocationRepository implements AudioFileLocationRepository {
  final Map<String, AudioFileLocationRecord> records = {};
  final List<List<String>> requestedBatches = [];
  int singleReadCount = 0;

  @override
  Future<AudioFileLocationRecord?> getCurrentLocation(
    String audioFileId,
  ) async {
    singleReadCount++;
    return records[audioFileId];
  }

  @override
  Future<List<AudioFileLocationRecord>> getCurrentLocations(
    List<String> audioFileIds,
  ) async {
    requestedBatches.add(List<String>.of(audioFileIds));
    return audioFileIds
        .where(records.containsKey)
        .map((audioFileId) => records[audioFileId]!)
        .toList(growable: false);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAudioFileMetadataRepository implements AudioFileMetadataRepository {
  final Map<String, AudioFileMetadataRecord> records = {};
  final List<List<String>> requestedBatches = [];
  int singleReadCount = 0;

  @override
  Future<AudioFileMetadataRecord?> getByAudioFileId(String audioFileId) async {
    singleReadCount++;
    return records[audioFileId];
  }

  @override
  Future<List<AudioFileMetadataRecord>> getByAudioFileIds(
    List<String> audioFileIds,
  ) async {
    requestedBatches.add(List<String>.of(audioFileIds));
    return audioFileIds
        .where(records.containsKey)
        .map((audioFileId) => records[audioFileId]!)
        .toList(growable: false);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeArtistRepository implements ArtistRepository {
  List<ArtistRecord> records = [];
  List<String> requestedIds = [];

  @override
  Future<List<ArtistRecord>> getByIds(List<String> artistIds) async {
    requestedIds = artistIds;
    return records
        .where((artist) => artistIds.contains(artist.artistId))
        .toList(growable: false);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAlbumRepository implements AlbumRepository {
  List<AlbumRecord> records = [];
  List<String> requestedIds = [];
  int getAllCallCount = 0;

  @override
  Future<List<AlbumRecord>> getByIds(List<String> albumIds) async {
    requestedIds = List<String>.of(albumIds);
    return records
        .where((album) => albumIds.contains(album.albumId))
        .toList(growable: false);
  }

  @override
  Future<List<AlbumRecord>> getAll() async {
    getAllCallCount++;
    return records;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTagRepository implements TagRepository {
  List<TagRecord> records = [];

  @override
  Future<List<TagRecord>> getTagsForTrack(String trackId) async => records;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

TrackRecord _track({
  required String trackId,
  required TrackRecordStatus status,
}) {
  return TrackRecord(
    trackId: trackId,
    createdAt: 100,
    updatedAt: 200,
    status: status,
  );
}

TrackMetadataRecord _trackMetadata({
  required String trackId,
  String? title,
  MetadataOrigin? titleOrigin,
  int? year,
  MetadataOrigin? yearOrigin,
  String? genre,
  MetadataOrigin? genreOrigin,
}) {
  return TrackMetadataRecord(
    trackId: trackId,
    title: title,
    titleOrigin: titleOrigin,
    titleSourceAudioFileId: null,
    year: year,
    yearOrigin: yearOrigin,
    yearSourceAudioFileId: null,
    genre: genre,
    genreOrigin: genreOrigin,
    genreSourceAudioFileId: null,
    comment: null,
    commentOrigin: null,
    commentSourceAudioFileId: null,
    artworkAssetId: null,
    artworkOrigin: null,
    artworkSourceAudioFileId: null,
    updatedAt: 200,
  );
}

ArtistRecord _artist(String id, String name) {
  return ArtistRecord(
    artistId: id,
    name: name,
    normalizedName: name.toLowerCase(),
    createdAt: 100,
    updatedAt: 200,
  );
}

AlbumRecord _album(String id, String title) {
  return AlbumRecord(
    albumId: id,
    title: title,
    normalizedTitle: title.toLowerCase(),
    releaseYear: null,
    releaseDate: null,
    albumType: null,
    edition: null,
    label: null,
    catalogNumber: null,
    createdAt: 100,
    updatedAt: 200,
  );
}

TagRecord _tag(String id, String name, String? color) {
  return TagRecord(
    tagId: id,
    name: name,
    normalizedName: name.toLowerCase(),
    color: color,
    createdAt: 100,
    updatedAt: 200,
  );
}

AudioFileLocationRecord _location(String audioFileId, String uri) {
  return AudioFileLocationRecord(
    locationId: 'location-$audioFileId',
    audioFileId: audioFileId,
    locationUri: uri,
    normalizedUri: uri,
    status: AudioFileLocationStatus.current,
    validFrom: 100,
    validTo: null,
  );
}

AudioFileMetadataRecord _audioMetadata(String audioFileId, {String? title}) {
  return AudioFileMetadataRecord(
    audioFileId: audioFileId,
    title: title,
    artist: null,
    album: null,
    trackNumber: null,
    trackTotal: null,
    year: null,
    artworkAssetId: null,
    coverMimeType: null,
    coverType: null,
    extraMetadataJson: null,
    readAt: 200,
  );
}

AudioFileRecord _audioFile({
  required String audioFileId,
  required String? trackId,
}) {
  return AudioFileRecord(
    audioFileId: audioFileId,
    trackId: trackId,
    fileSize: 12000000,
    modifiedAt: 150,
    format: 'flac',
    codec: 'FLAC',
    durationMs: 240000,
    bitrate: 800000,
    sampleRate: 96000,
    channels: 2,
    bitDepth: 24,
    fingerprintValue: null,
    fingerprintAlgorithm: null,
    fingerprintVersion: null,
    fingerprintedAt: null,
    createdAt: 100,
    updatedAt: 200,
  );
}
