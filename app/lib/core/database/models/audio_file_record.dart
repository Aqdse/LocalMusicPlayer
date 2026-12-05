class AudioFileRecord {
  const AudioFileRecord({
    required this.audioFileId,
    required this.trackId,
    required this.fileSize,
    required this.modifiedAt,
    required this.format,
    required this.codec,
    required this.durationMs,
    required this.bitrate,
    required this.sampleRate,
    required this.channels,
    required this.bitDepth,
    required this.fingerprintValue,
    required this.fingerprintAlgorithm,
    required this.fingerprintVersion,
    required this.fingerprintedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String audioFileId;
  final String? trackId;

  final int? fileSize;
  final int? modifiedAt;
  final String? format;
  final String? codec;

  final int? durationMs;
  final int? bitrate;
  final int? sampleRate;
  final int? channels;
  final int? bitDepth;

  final String? fingerprintValue;
  final String? fingerprintAlgorithm;
  final String? fingerprintVersion;
  final int? fingerprintedAt;

  final int createdAt;
  final int updatedAt;
}