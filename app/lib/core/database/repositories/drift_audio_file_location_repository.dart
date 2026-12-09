import '../contracts/audio_file_location_repository.dart';
import '../daos/audio_file_locations_dao.dart';
import '../database.dart';
import '../models/audio_file_location_record.dart';

class DriftAudioFileLocationRepository implements AudioFileLocationRepository {
  DriftAudioFileLocationRepository(this._locationsDao);

  final AudioFileLocationsDao _locationsDao;

  @override
  Future<void> addInitialLocation({
    required String locationId,
    required String audioFileId,
    required String locationUri,
    required String normalizedUri,
    required int validFrom,
  }) async {
    await _locationsDao.addInitialLocation(
      locationId: locationId,
      audioFileId: audioFileId,
      locationUri: locationUri,
      normalizedUri: normalizedUri,
      validFrom: validFrom,
    );
  }

  @override
  Future<void> moveToNewLocation({
    required String locationId,
    required String audioFileId,
    required String locationUri,
    required String normalizedUri,
    required int movedAt,
  }) async {
    await _locationsDao.moveToNewLocation(
      locationId: locationId,
      audioFileId: audioFileId,
      locationUri: locationUri,
      normalizedUri: normalizedUri,
      movedAt: movedAt,
    );
  }

  @override
  Future<AudioFileLocationRecord?> getCurrentLocation(
    String audioFileId,
  ) async {
    final location = await _locationsDao.getCurrentLocation(audioFileId);
    return location == null ? null : _toRecord(location);
  }

  @override
  Future<AudioFileLocationRecord?> getCurrentLocationByNormalizedUri(
    String normalizedUri,
  ) async {
    final location = await _locationsDao.getCurrentLocationByNormalizedUri(
      normalizedUri,
    );
    return location == null ? null : _toRecord(location);
  }

  @override
  Future<List<AudioFileLocationRecord>> getCurrentLocations(
    List<String> audioFileIds,
  ) async {
    final locations = await _locationsDao.getCurrentLocations(audioFileIds);
    return locations.map(_toRecord).toList(growable: false);
  }

  @override
  Future<List<AudioFileLocationRecord>> getLocationHistory(
    String audioFileId,
  ) async {
    final locations = await _locationsDao.getLocationHistory(audioFileId);
    return locations.map(_toRecord).toList(growable: false);
  }

  AudioFileLocationRecord _toRecord(AudioFileLocation location) {
    return AudioFileLocationRecord(
      locationId: location.locationId,
      audioFileId: location.audioFileId,
      locationUri: location.locationUri,
      normalizedUri: location.normalizedUri,
      status: location.isCurrent == 1
          ? AudioFileLocationStatus.current
          : AudioFileLocationStatus.historical,
      validFrom: location.validFrom,
      validTo: location.validTo,
    );
  }
}
