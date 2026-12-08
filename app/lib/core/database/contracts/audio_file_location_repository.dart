import '../models/audio_file_location_record.dart';

abstract interface class AudioFileLocationRepository {
  Future<void> addInitialLocation({
    required String locationId,
    required String audioFileId,
    required String locationUri,
    required String normalizedUri,
    required int validFrom,
  });

  Future<void> moveToNewLocation({
    required String locationId,
    required String audioFileId,
    required String locationUri,
    required String normalizedUri,
    required int movedAt,
  });

  Future<AudioFileLocationRecord?> getCurrentLocation(String audioFileId);

  /// Finds the current location by its normalized URI.
  ///
  /// Historical locations are excluded. The normalized URI is unique
  /// among current locations.
  Future<AudioFileLocationRecord?> getCurrentLocationByNormalizedUri(
    String normalizedUri,
  );

  Future<List<AudioFileLocationRecord>> getCurrentLocations(
    List<String> audioFileIds,
  );

  Future<List<AudioFileLocationRecord>> getLocationHistory(String audioFileId);
}
