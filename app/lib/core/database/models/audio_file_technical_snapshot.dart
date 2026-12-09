/// Complete set of technical properties observed for one physical Audio File.
///
/// Nullable values are explicit: when this snapshot is registered, null clears
/// the corresponding stored technical property.
class AudioFileTechnicalSnapshot {
  const AudioFileTechnicalSnapshot({
    required this.fileSize,
    required this.modifiedAt,
    required this.format,
    required this.codec,
    required this.durationMs,
    required this.bitrate,
    required this.sampleRate,
    required this.channels,
    required this.bitDepth,
  });

  final int? fileSize;
  final int? modifiedAt;
  final String? format;
  final String? codec;
  final int? durationMs;
  final int? bitrate;
  final int? sampleRate;
  final int? channels;
  final int? bitDepth;
}
