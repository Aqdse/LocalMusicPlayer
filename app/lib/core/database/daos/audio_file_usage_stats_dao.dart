import 'package:drift/drift.dart';

import '../database.dart';

class AudioFileUsageStatsDao extends DatabaseAccessor<AppDatabase> {
  AudioFileUsageStatsDao(super.attachedDatabase);

  /// Records one playback session already recognized by the application layer.
  ///
  /// The DAO does not decide whether a session qualifies as a playback.
  /// [playedDurationMs] is the actual listened duration, excluding skipped
  /// portions. A zero duration is allowed.
  ///
  /// The operation atomically increments play_count and total_played_ms.
  /// [playedAt] is stored as both last_used_at and updated_at.
  ///
  /// Returns the number of affected rows.
  Future<int> recordPlayback({
    required String audioFileId,
    required int playedDurationMs,
    required int playedAt,
  }) async {
    if (playedDurationMs < 0) {
      throw ArgumentError.value(
        playedDurationMs,
        'playedDurationMs',
        'Must not be negative.',
      );
    }

    return attachedDatabase.customInsert(
      '''
      INSERT INTO audio_file_usage_stats (
        audio_file_id,
        play_count,
        total_played_ms,
        last_used_at,
        updated_at
      )
      VALUES (?, 1, ?, ?, ?)
      ON CONFLICT(audio_file_id) DO UPDATE SET
        play_count = play_count + 1,
        total_played_ms = total_played_ms + excluded.total_played_ms,
        last_used_at = excluded.last_used_at,
        updated_at = excluded.updated_at
      ''',
      variables: [
        Variable<String>(audioFileId),
        Variable<int>(playedDurationMs),
        Variable<int>(playedAt),
        Variable<int>(playedAt),
      ],
      updates: {attachedDatabase.audioFileUsageStats},
    );
  }

  /// Returns usage statistics for an Audio File Object,
  /// or null if no statistics exist.
  Future<AudioFileUsageStat?> getByAudioFileId(String audioFileId) {
    return (attachedDatabase.select(attachedDatabase.audioFileUsageStats)
          ..where((stats) => stats.audioFileId.equals(audioFileId)))
        .getSingleOrNull();
  }

  /// Deletes usage statistics for an Audio File Object.
  ///
  /// The Audio File Object itself is not deleted.
  /// Returns 0 if no statistics exist.
  Future<int> deleteByAudioFileId(String audioFileId) {
    return (attachedDatabase.delete(
      attachedDatabase.audioFileUsageStats,
    )..where((stats) => stats.audioFileId.equals(audioFileId))).go();
  }
}
