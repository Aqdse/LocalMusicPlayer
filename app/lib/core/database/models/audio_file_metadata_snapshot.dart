/// Embedded textual metadata read from an Audio File.
///
/// Artwork columns are deliberately excluded so Scanner metadata updates
/// cannot erase artwork references managed by the Artwork subsystem.
/// Nullable values in a supplied snapshot explicitly clear stored text fields.
class AudioFileMetadataSnapshot {
  const AudioFileMetadataSnapshot({
    required this.title,
    required this.artist,
    required this.album,
    required this.trackNumber,
    required this.trackTotal,
    required this.year,
    required this.extraMetadataJson,
    required this.readAt,
  });

  final String? title;
  final String? artist;
  final String? album;
  final int? trackNumber;
  final int? trackTotal;
  final int? year;
  final String? extraMetadataJson;

  /// UTC Unix milliseconds when embedded metadata was read.
  final int readAt;
}
