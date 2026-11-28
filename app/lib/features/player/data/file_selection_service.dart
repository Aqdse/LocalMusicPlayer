import 'package:file_selector/file_selector.dart';

class SelectedAudioFile {
  final String name;
  final String path;
  final String extension;
  final int sizeBytes;

  const SelectedAudioFile({
    required this.name,
    required this.path,
    required this.extension,
    required this.sizeBytes,
  });
}

class FileSelectionService {
  static const List<String> supportedExtensions = [
    'mp3',
    'flac',
    'wav',
    'ogg',
    'opus',
    'm4a',
  ];

  Future<SelectedAudioFile?> selectAudioFile() async {
    const typeGroup = XTypeGroup(
      label: 'Audio files',
      extensions: supportedExtensions,
    );

    final file = await openFile(acceptedTypeGroups: [typeGroup]);

    if (file == null) {
      return null;
    }

    final size = await file.length();

    final extension = file.name.contains('.')
        ? file.name.split('.').last.toLowerCase()
        : '';

    return SelectedAudioFile(
      name: file.name,
      path: file.path,
      extension: extension,
      sizeBytes: size,
    );
  }
}
