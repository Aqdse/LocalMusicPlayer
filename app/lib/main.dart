import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';

import 'app/lmp_app.dart';

void main() {
  if (Platform.isWindows) {
    JustAudioMediaKit.ensureInitialized(
      windows: true,
      linux: false,
    );
  }

  runApp(const LmpApp());
}
