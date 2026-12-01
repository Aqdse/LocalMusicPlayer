import 'package:drift/drift.dart';

import '../database.dart';

class PlaybackStateDao extends DatabaseAccessor<AppDatabase> {
  PlaybackStateDao(super.attachedDatabase);

  /// Returns the saved playback state, or null if no state exists.
  ///
  /// The table stores at most one row, identified by state_id = 1.
  Future<PlaybackStateData?> getState() {
    return (attachedDatabase.select(
      attachedDatabase.playbackState,
    )..where((state) => state.stateId.equals(1))).getSingleOrNull();
  }

  /// Saves the complete playback state.
  ///
  /// Inserts the singleton row or atomically updates the existing one.
  ///
  /// A Track may be saved without an Audio File. When an Audio File
  /// is provided, SQLite verifies that it belongs to the specified Track.
  ///
  /// The DAO does not select Tracks or Audio Files and does not decide
  /// which physical file should be used for playback.
  ///
  /// Returns the number of affected rows.
  Future<int> saveState({
    required String? currentTrackId,
    required String? currentAudioFileId,
    required int positionMs,
    required double volume,
    required String repeatMode,
    required bool shuffleEnabled,
    required bool wasPlaying,
    required int updatedAt,
  }) async {
    if (positionMs < 0) {
      throw ArgumentError.value(
        positionMs,
        'positionMs',
        'Must not be negative.',
      );
    }

    if (!volume.isFinite || volume < 0.0 || volume > 1.0) {
      throw ArgumentError.value(
        volume,
        'volume',
        'Must be a finite value between 0.0 and 1.0.',
      );
    }

    const allowedRepeatModes = {'off', 'one', 'all'};

    if (!allowedRepeatModes.contains(repeatMode)) {
      throw ArgumentError.value(
        repeatMode,
        'repeatMode',
        'Expected off, one or all.',
      );
    }

    return attachedDatabase.customInsert(
      '''
      INSERT INTO playback_state (
        state_id,
        current_track_id,
        current_audio_file_id,
        position_ms,
        volume,
        repeat_mode,
        shuffle_enabled,
        was_playing,
        updated_at
      )
      VALUES (1, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(state_id) DO UPDATE SET
        current_track_id = excluded.current_track_id,
        current_audio_file_id = excluded.current_audio_file_id,
        position_ms = excluded.position_ms,
        volume = excluded.volume,
        repeat_mode = excluded.repeat_mode,
        shuffle_enabled = excluded.shuffle_enabled,
        was_playing = excluded.was_playing,
        updated_at = excluded.updated_at
      ''',
      variables: [
        Variable<String>(currentTrackId),
        Variable<String>(currentAudioFileId),
        Variable<int>(positionMs),
        Variable<double>(volume),
        Variable<String>(repeatMode),
        Variable<int>(shuffleEnabled ? 1 : 0),
        Variable<int>(wasPlaying ? 1 : 0),
        Variable<int>(updatedAt),
      ],
      updates: {attachedDatabase.playbackState},
    );
  }

  /// Deletes the saved playback state.
  ///
  /// Returns 0 if no state exists.
  Future<int> clearState() {
    return attachedDatabase.delete(attachedDatabase.playbackState).go();
  }
}
