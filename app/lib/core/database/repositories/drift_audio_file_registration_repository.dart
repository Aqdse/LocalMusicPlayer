// ignore: experimental_member_use
import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:sqlite3/sqlite3.dart' show SqliteException, SqlExtendedError;

import '../contracts/audio_file_registration_repository.dart';
import '../daos/audio_file_registration_dao.dart';
import '../models/audio_file_registration_request.dart';
import '../models/audio_file_registration_result.dart';

/// Drift-backed implementation of atomic Audio File registration.
class DriftAudioFileRegistrationRepository
    implements AudioFileRegistrationRepository {
  DriftAudioFileRegistrationRepository(this._registrationDao);

  final AudioFileRegistrationDao _registrationDao;

  @override
  Future<AudioFileRegistrationResult> registerFile(
    AudioFileRegistrationRequest request,
  ) async {
    try {
      return await _registrationDao.registerFile(request);
    } catch (error) {
      if (error is Error) {
        rethrow;
      }

      final conflict = _mapConstraintConflict(error);
      if (conflict != null) {
        return conflict;
      }

      return const AudioFileRegistrationFailure(
        reason:
            AudioFileRegistrationFailureReason.unexpectedPersistenceFailure,
      );
    }
  }

  AudioFileRegistrationConflict? _mapConstraintConflict(Object error) {
    final cause = _unwrapRemoteException(error);
    if (cause is! SqliteException) {
      return null;
    }

    final isUniqueConstraint =
        cause.extendedResultCode == SqlExtendedError.SQLITE_CONSTRAINT_UNIQUE;
    final isPrimaryKeyConstraint =
        cause.extendedResultCode ==
        SqlExtendedError.SQLITE_CONSTRAINT_PRIMARYKEY;
    if (!isUniqueConstraint && !isPrimaryKeyConstraint) {
      return null;
    }

    return switch (cause.message) {
      'UNIQUE constraint failed: audio_file_locations.normalized_uri' =>
        const AudioFileRegistrationConflict(
          reason:
              AudioFileRegistrationConflictReason
                  .normalizedUriOwnedByAnotherAudioFile,
        ),
      'UNIQUE constraint failed: audio_file_locations.audio_file_id' =>
        const AudioFileRegistrationConflict(
          reason: AudioFileRegistrationConflictReason.currentLocationChanged,
        ),
      'UNIQUE constraint failed: audio_files.audio_file_id' ||
      'PRIMARY KEY constraint failed: audio_files.audio_file_id' =>
        const AudioFileRegistrationConflict(
          reason: AudioFileRegistrationConflictReason.audioFileIdCollision,
        ),
      'UNIQUE constraint failed: audio_file_locations.location_id' ||
      'PRIMARY KEY constraint failed: audio_file_locations.location_id' =>
        const AudioFileRegistrationConflict(
          reason: AudioFileRegistrationConflictReason.locationIdCollision,
        ),
      'UNIQUE constraint failed: source_audio_files.source_id, source_audio_files.location_id' ||
      'PRIMARY KEY constraint failed: source_audio_files.source_id, source_audio_files.location_id' =>
        const AudioFileRegistrationConflict(
          reason:
              AudioFileRegistrationConflictReason.sourceAssociationMismatch,
        ),
      _ => null,
    };
  }

  Object _unwrapRemoteException(Object error) {
    if (error is DriftRemoteException) {
      return _unwrapRemoteException(error.remoteCause);
    }
    return error;
  }
}
