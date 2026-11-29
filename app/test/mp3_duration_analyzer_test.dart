import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/features/media_library/data/mp3_duration_analyzer.dart';

void main() {
  group('Mp3DurationAnalyzer', () {
    test('counts a continuous MPEG-1 Layer III frame sequence', () {
      final bytes = _frames([9, 9, 9, 9]);

      expect(Mp3DurationAnalyzer.durationMilliseconds(bytes), 104);
    });

    test('supports VBR frames with different bitrates', () {
      final bytes = _frames([9, 11, 9, 11]);

      expect(Mp3DurationAnalyzer.durationMilliseconds(bytes), 104);
    });

    test('ignores isolated sync-like bytes before the real frame sequence', () {
      final falseSync = Uint8List.fromList([
        0xff,
        0xfb,
        0x90,
        0x64,
        0x11,
        0x22,
      ]);
      final audio = _frames([9, 9, 9, 9]);
      final bytes = Uint8List.fromList([...falseSync, ...audio]);

      expect(Mp3DurationAnalyzer.durationMilliseconds(bytes), 104);
    });

    test('skips an ID3v2 tag before the audio frames', () {
      final audio = _frames([9, 9, 9, 9]);
      // ID3v2 header with a 5-byte tag payload.
      final tag = Uint8List.fromList([
        0x49,
        0x44,
        0x33,
        0x04,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x05,
        1,
        2,
        3,
        4,
        5,
      ]);
      final bytes = Uint8List.fromList([...tag, ...audio]);

      expect(Mp3DurationAnalyzer.durationMilliseconds(bytes), 104);
    });

    test('returns null when there is no reliable frame sequence', () {
      final bytes = Uint8List.fromList([0, 1, 2, 3, 0xff, 0xfb, 0x90, 0x64]);

      expect(Mp3DurationAnalyzer.durationMilliseconds(bytes), isNull);
    });
  });
}

/// Creates synthetic MPEG-1 Layer III frames. Bitrate indexes 9 and 11
/// correspond to 128 and 192 kbit/s at 44.1 kHz.
Uint8List _frames(List<int> bitrateIndexes) {
  final output = <int>[];

  for (final bitrateIndex in bitrateIndexes) {
    final header = 0xfffb0000 | (bitrateIndex << 12) | 0x0064;
    final headerBytes = [
      (header >> 24) & 0xff,
      (header >> 16) & 0xff,
      (header >> 8) & 0xff,
      header & 0xff,
    ];

    final bitrateKbps = bitrateIndex == 9 ? 128 : 192;
    final frameLength = 144 * bitrateKbps * 1000 ~/ 44100;
    output
      ..addAll(headerBytes)
      ..addAll(List<int>.filled(frameLength - 4, 0));
  }

  return Uint8List.fromList(output);
}
