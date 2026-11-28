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

  static const XTypeGroup _audioTypeGroup = XTypeGroup(
    label: 'Audio files',
    extensions: supportedExtensions,
  );

  /// Выбор одного аудиофайла.
  Future<SelectedAudioFile?> selectAudioFile() async {
    final file = await openFile(acceptedTypeGroups: [_audioTypeGroup]);

    if (file == null) {
      return null;
    }

    return _convertFile(file);
  }

  /// Выбор нескольких аудиофайлов.
  ///
  /// Порядок элементов соответствует порядку,
  /// возвращённому системным диалогом выбора файлов.
  Future<List<SelectedAudioFile>> selectAudioFiles() async {
    final files = await openFiles(acceptedTypeGroups: [_audioTypeGroup]);

    final selectedFiles = <SelectedAudioFile>[];

    for (final file in files) {
      selectedFiles.add(await _convertFile(file));
    }

    return selectedFiles;
  }

  Future<SelectedAudioFile> _convertFile(XFile file) async {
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
