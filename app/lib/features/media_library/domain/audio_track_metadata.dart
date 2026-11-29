import 'dart:typed_data';

/// Metadata describing a music recording and its physical audio file.
///
/// This model belongs to Media Library; it is not part of playback state.
class AudioTrackMetadata {
  final String? title;
  final String? artist;
  final String? album;
  final int? durationMs;
  final int? bitrate;
  final int? sampleRate;
  final int? trackNumber;
  final int? trackTotal;
  final int? year;
  final Uint8List? coverBytes;
  final String? coverMimeType;
  final String? coverType;

  const AudioTrackMetadata({
    this.title,
    this.artist,
    this.album,
    this.durationMs,
    this.bitrate,
    this.sampleRate,
    this.trackNumber,
    this.trackTotal,
    this.year,
    this.coverBytes,
    this.coverMimeType,
    this.coverType,
  });

  String get formattedDuration {
    if (durationMs == null) return 'Неизвестно';

    final duration = Duration(milliseconds: durationMs!);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;

    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  AudioTrackMetadata withDuration(Duration? duration) {
    return AudioTrackMetadata(
      title: title,
      artist: artist,
      album: album,
      durationMs: duration?.inMilliseconds ?? durationMs,
      bitrate: bitrate,
      sampleRate: sampleRate,
      trackNumber: trackNumber,
      trackTotal: trackTotal,
      year: year,
      coverBytes: coverBytes,
      coverMimeType: coverMimeType,
      coverType: coverType,
    );
  }
}
