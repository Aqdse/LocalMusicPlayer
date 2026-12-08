import '../../../core/storage/storage_file_entry.dart';

/// Applies the v1 extension allow-list to files discovered by Storage.
///
/// This is a cheap candidate filter, not proof that the resource contains an
/// audio stream. The file processor remains responsible for validating the
/// actual resource contents.
final class AudioFileFilter {
  const AudioFileFilter();

  /// Extensions recognized by the project's current audio metadata parser.
  ///
  /// Keep this list centralized so Scanner does not invoke parsers for every
  /// file in a Source. Extensions are lowercase and include the leading dot.
  static const Set<String> supportedExtensions = {
    '.mp3',
    '.flac',
    '.mp4',
    '.m4a',
    '.ape',
    '.ogg',
    '.opus',
    '.wav',
    '.webm',
    '.mkv',
    '.aif',
    '.aiff',
    '.aifc',
    '.mov',
  };

  /// Returns whether [entry] has an extension in the v1 allow-list.
  ///
  /// MIME type is deliberately not used as the authority: Storage providers
  /// may omit it or report generic values for otherwise valid audio files.
  bool supports(StorageFileEntry entry) {
    return supportsFileName(entry.displayName);
  }

  /// Filename-only variant, exposed to keep the extension policy testable.
  bool supportsFileName(String fileName) {
    final extensionStart = fileName.lastIndexOf('.');
    if (extensionStart <= 0 || extensionStart == fileName.length - 1) {
      return false;
    }

    final extension = fileName.substring(extensionStart).toLowerCase();
    return supportedExtensions.contains(extension);
  }
}
