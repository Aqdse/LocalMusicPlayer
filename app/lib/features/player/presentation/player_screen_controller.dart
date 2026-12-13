import '../data/file_selection_service.dart';

/// App-facing command surface for loading a selected file into PlayerScreen.
class PlayerScreenController {
  Future<void> Function(SelectedAudioFile file)? _loadFile;

  void attach(Future<void> Function(SelectedAudioFile file) loadFile) {
    _loadFile = loadFile;
  }

  void detach() {
    _loadFile = null;
  }

  Future<void> loadFile(SelectedAudioFile file) async {
    final handler = _loadFile;
    if (handler == null) {
      throw StateError('PlayerScreen is not ready to load a file.');
    }
    await handler(file);
  }
}
