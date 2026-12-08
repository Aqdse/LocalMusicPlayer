import 'package:drift/drift.dart';

import '../database.dart';

class AudioFileLocationsDao extends DatabaseAccessor<AppDatabase> {
  AudioFileLocationsDao(super.attachedDatabase);

  /// Registers the first known location of an Audio File Object.
  ///
  /// This operation only writes to the database.
  /// It does not create, copy, move or modify the physical file.
  ///
  /// An Audio File Object may have only one current location.
  Future<int> addInitialLocation({
    required String locationId,
    required String audioFileId,
    required String locationUri,
    required String normalizedUri,
    required int validFrom,
  }) {
    return attachedDatabase.transaction(() async {
      final existingCurrent = await _getCurrentLocation(audioFileId);
      if (existingCurrent != null) {
        throw StateError('Audio File Object already has a current location.');
      }
      return attachedDatabase
          .into(attachedDatabase.audioFileLocations)
          .insert(
            AudioFileLocationsCompanion.insert(
              locationId: locationId,
              audioFileId: audioFileId,
              locationUri: locationUri,
              normalizedUri: normalizedUri,
              isCurrent: 1,
              validFrom: validFrom,
            ),
          );
    });
  }

  /// Records a move of an Audio File Object to a new location.
  ///
  /// The previous location is preserved in history.
  /// Both database changes are performed in one transaction.
  ///
  /// [movedAt] becomes the end time of the previous location
  /// and the start time of the new location.
  Future<int> moveToNewLocation({
    required String locationId,
    required String audioFileId,
    required String locationUri,
    required String normalizedUri,
    required int movedAt,
  }) {
    return attachedDatabase.transaction(() async {
      final current = await _getCurrentLocation(audioFileId);
      if (current == null) {
        throw StateError(
          'Cannot move an Audio File Object without a current location.',
        );
      }

      if (normalizedUri == current.normalizedUri) {
        throw ArgumentError.value(
          normalizedUri,
          'normalizedUri',
          'The new location must differ from the current location.',
        );
      }
      if (movedAt < current.validFrom) {
        throw ArgumentError.value(
          movedAt,
          'movedAt',
          'The move time cannot be earlier than the current location start.',
        );
      }
      await (attachedDatabase.update(attachedDatabase.audioFileLocations)
            ..where(
              (location) =>
                  location.locationId.equals(current.locationId) &
                  location.audioFileId.equals(audioFileId) &
                  location.isCurrent.equals(1),
            ))
          .write(
            AudioFileLocationsCompanion(
              isCurrent: const Value(0),
              validTo: Value(movedAt),
            ),
          );
      return attachedDatabase
          .into(attachedDatabase.audioFileLocations)
          .insert(
            AudioFileLocationsCompanion.insert(
              locationId: locationId,
              audioFileId: audioFileId,
              locationUri: locationUri,
              normalizedUri: normalizedUri,
              isCurrent: 1,
              validFrom: movedAt,
            ),
          );
    });
  }

  /// Returns the current location of an Audio File Object,
  /// or null if no current location exists.
  Future<AudioFileLocation?> getCurrentLocation(String audioFileId) {
    return _getCurrentLocation(audioFileId);
  }

  /// Finds a current location by its normalized URI.
  ///
  /// Historical locations are excluded. The normalized URI is unique
  /// among current locations.
  Future<AudioFileLocation?> getCurrentLocationByNormalizedUri(
    String normalizedUri,
  ) {
    return (attachedDatabase.select(attachedDatabase.audioFileLocations)
          ..where(
            (location) =>
                location.normalizedUri.equals(normalizedUri) &
                location.isCurrent.equals(1),
          ))
        .getSingleOrNull();
  }

  /// Returns current locations for the supplied Audio Files in one query.
  ///
  /// Audio Files without a current location are omitted.
  /// Returns an empty list without querying the database when
  /// [audioFileIds] is empty.
  Future<List<AudioFileLocation>> getCurrentLocations(
    List<String> audioFileIds,
  ) {
    if (audioFileIds.isEmpty) {
      return Future.value(const []);
    }

    return (attachedDatabase.select(attachedDatabase.audioFileLocations)..where(
          (location) =>
              location.audioFileId.isIn(audioFileIds) &
              location.isCurrent.equals(1),
        ))
        .get();
  }

  /// Returns the complete location history of an Audio File Object.
  ///
  /// Results are ordered chronologically.
  Future<List<AudioFileLocation>> getLocationHistory(String audioFileId) {
    return (attachedDatabase.select(attachedDatabase.audioFileLocations)
          ..where((location) => location.audioFileId.equals(audioFileId))
          ..orderBy([
            (location) => OrderingTerm.asc(location.validFrom),
            (location) => OrderingTerm.asc(location.locationId),
          ]))
        .get();
  }

  Future<AudioFileLocation?> _getCurrentLocation(String audioFileId) {
    return (attachedDatabase.select(attachedDatabase.audioFileLocations)..where(
          (location) =>
              location.audioFileId.equals(audioFileId) &
              location.isCurrent.equals(1),
        ))
        .getSingleOrNull();
  }
}
