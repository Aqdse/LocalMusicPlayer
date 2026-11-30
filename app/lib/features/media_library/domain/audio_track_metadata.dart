
import 'dart:typed_data';

/// Metadata describing a music recording through its embedded descriptive tags.
///
/// This model contains information read from the audio file, such as title,
/// artist, album and artwork. Technical properties of the physical file are
/// stored separately in AudioFileProperties.
class AudioTrackMetadata {
  final String? title;
  final String? artist;
  final String? album;
  final int? trackNumber;
  final int? trackTotal;
  final int? year;
  final Uint8List? coverBytes;
  final String? coverMimeType;
  final String? coverType;

  const AudioTrackMetadata({
    this.title,
    this.artist,
    this.album,
    this.trackNumber,
    this.trackTotal,
    this.year,
    this.coverBytes,
    this.coverMimeType,
    this.coverType,
  });
}
