/// Technical properties of one physical audio file.
///
/// These values describe the encoded file, not the musical recording.
/// They must not be used as user tags or Audio Analysis results.
class AudioFileProperties {
  final Duration? duration;
  final int? bitrate;
  final int? sampleRate;

  const AudioFileProperties({
    this.duration,
    this.bitrate,
    this.sampleRate,
  });
}
