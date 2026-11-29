import 'dart:typed_data';

/// Calculates MP3 duration by counting a continuous sequence of MPEG Layer III
/// frames. A candidate sequence is accepted only after three consecutive,
/// structurally valid frames with matching MPEG version and sample rate.
///
/// Requiring a frame sequence prevents isolated sync-like byte patterns in
/// tags or other payload data from being counted as audio. If a damaged region
/// interrupts the stream, scanning resumes and later valid frame sequences
/// are also counted.
class Mp3DurationAnalyzer {
  static const int _minimumSyncFrames = 3;

  static const List<int> _mpeg1Layer3Bitrates = <int>[
    0,
    32,
    40,
    48,
    56,
    64,
    80,
    96,
    112,
    128,
    160,
    192,
    224,
    256,
    320,
    0,
  ];

  static const List<int> _mpeg2Layer3Bitrates = <int>[
    0,
    8,
    16,
    24,
    32,
    40,
    48,
    56,
    64,
    80,
    96,
    112,
    128,
    144,
    160,
    0,
  ];

  /// Returns the encoded stream duration in milliseconds, or null when no
  /// reliable sequence of MP3 frames is found.
  static int? durationMilliseconds(Uint8List bytes) {
    var searchOffset = _audioStartOffset(bytes);
    var totalMicroseconds = 0;
    var countedFrames = 0;

    while (searchOffset + 4 <= bytes.length) {
      final chainStart = _findFrameChainStart(bytes, searchOffset);
      if (chainStart == null) break;

      var offset = chainStart;
      final firstHeader = _parseHeader(bytes, offset)!;
      final versionBits = firstHeader.versionBits;
      final sampleRate = firstHeader.sampleRate;

      while (offset + 4 <= bytes.length) {
        final header = _parseHeader(bytes, offset);
        if (header == null ||
            header.versionBits != versionBits ||
            header.sampleRate != sampleRate) {
          break;
        }

        totalMicroseconds +=
            (header.samplesPerFrame * 1000000 / header.sampleRate).round();
        countedFrames++;
        offset += header.frameLength;
      }

      // Move beyond the sequence just counted. If it ended at damaged data,
      // resume one byte later so a subsequent valid sequence can be recovered.
      searchOffset = offset > chainStart ? offset : chainStart + 1;
    }

    if (countedFrames < _minimumSyncFrames) return null;
    return (totalMicroseconds / 1000).round();
  }

  static int? _findFrameChainStart(Uint8List bytes, int fromOffset) {
    for (var offset = fromOffset; offset + 4 <= bytes.length; offset++) {
      final first = _parseHeader(bytes, offset);
      if (first == null) continue;

      final secondOffset = offset + first.frameLength;
      if (secondOffset + 4 > bytes.length) continue;
      final second = _parseHeader(bytes, secondOffset);
      if (second == null || !_headersMatch(first, second)) continue;

      final thirdOffset = secondOffset + second.frameLength;
      if (thirdOffset + 4 > bytes.length) continue;
      final third = _parseHeader(bytes, thirdOffset);
      if (third == null || !_headersMatch(first, third)) continue;

      return offset;
    }

    return null;
  }

  static bool _headersMatch(_Mp3FrameHeader first, _Mp3FrameHeader other) {
    return first.versionBits == other.versionBits &&
        first.sampleRate == other.sampleRate;
  }

  static int _audioStartOffset(Uint8List bytes) {
    if (bytes.length >= 10 &&
        bytes[0] == 0x49 &&
        bytes[1] == 0x44 &&
        bytes[2] == 0x33) {
      final size =
          ((bytes[6] & 0x7f) << 21) |
          ((bytes[7] & 0x7f) << 14) |
          ((bytes[8] & 0x7f) << 7) |
          (bytes[9] & 0x7f);
      final footer = (bytes[5] & 0x10) != 0 ? 10 : 0;
      final start = 10 + size + footer;
      return start <= bytes.length ? start : bytes.length;
    }
    return 0;
  }

  static _Mp3FrameHeader? _parseHeader(Uint8List bytes, int offset) {
    if (offset + 4 > bytes.length) return null;

    final value =
        (bytes[offset] << 24) |
        (bytes[offset + 1] << 16) |
        (bytes[offset + 2] << 8) |
        bytes[offset + 3];

    if (((value >> 21) & 0x7ff) != 0x7ff) return null;

    final versionBits = (value >> 19) & 0x3;
    final layerBits = (value >> 17) & 0x3;
    final bitrateIndex = (value >> 12) & 0xf;
    final sampleRateIndex = (value >> 10) & 0x3;

    // Reserved MPEG version, non-Layer-III audio, free/invalid bitrate,
    // and reserved sample-rate index are not supported.
    if (versionBits == 1 ||
        layerBits != 1 ||
        bitrateIndex == 0 ||
        bitrateIndex == 15 ||
        sampleRateIndex == 3) {
      return null;
    }

    final isMpeg1 = versionBits == 3;
    const baseSampleRates = <int>[44100, 48000, 32000];
    var sampleRate = baseSampleRates[sampleRateIndex];
    if (versionBits == 2) sampleRate ~/= 2;
    if (versionBits == 0) sampleRate ~/= 4;

    final bitrateKbps = (isMpeg1
        ? _mpeg1Layer3Bitrates
        : _mpeg2Layer3Bitrates)[bitrateIndex];
    final bitrate = bitrateKbps * 1000;
    final padding = (value >> 9) & 1;
    final samplesPerFrame = isMpeg1 ? 1152 : 576;
    final frameCoefficient = isMpeg1 ? 144 : 72;
    final frameLength = (frameCoefficient * bitrate ~/ sampleRate) + padding;

    if (frameLength < 24 || offset + frameLength > bytes.length) return null;

    return _Mp3FrameHeader(
      versionBits: versionBits,
      sampleRate: sampleRate,
      samplesPerFrame: samplesPerFrame,
      frameLength: frameLength,
    );
  }
}

class _Mp3FrameHeader {
  final int versionBits;
  final int sampleRate;
  final int samplesPerFrame;
  final int frameLength;

  const _Mp3FrameHeader({
    required this.versionBits,
    required this.sampleRate,
    required this.samplesPerFrame,
    required this.frameLength,
  });
}
