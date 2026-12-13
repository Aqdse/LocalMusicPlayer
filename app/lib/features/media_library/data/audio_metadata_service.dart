
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:audio_metadata_reader/audio_metadata_reader.dart'
    as audio_metadata;

import '../core/audio_metadata_reader.dart';
import '../domain/audio_track_metadata.dart';

/// Reads descriptive metadata embedded in an audio file.
///
/// Technical properties are handled separately by AudioFileInspector.
class AudioMetadataService implements AudioMetadataReader {
  /// Converts optional numeric tags to valid positive values.
  ///
  /// Some files contain zero or negative track/year values. Those values
  /// mean "not provided" for our metadata contract and must not reach DB
  /// validation as invalid snapshots.
  static int? normalizePositiveInteger(Object? value) {
    if (value is! int || value <= 0) return null;
    return value;
  }

  @override
  Future<AudioTrackMetadata> readMetadata(String path) async {
    final data = await Isolate.run(() {
      final file = File(path);

      if (path.toLowerCase().endsWith('.mp3')) {
        final rawMetadata = audio_metadata.readAllMetadata(
          file,
          getImage: true,
        );

        if (rawMetadata is audio_metadata.Mp3Metadata) {
          final picture = rawMetadata.pictures.isNotEmpty
              ? rawMetadata.pictures.first
              : null;

          return <String, Object?>{
            'title': rawMetadata.songName,
            'artist':
                rawMetadata.bandOrOrchestra ??
                rawMetadata.leadPerformer ??
                rawMetadata.originalArtist,
            'album': rawMetadata.album,
            'trackNumber': rawMetadata.trackNumber,
            'trackTotal': rawMetadata.trackTotal,
            'year': rawMetadata.originalReleaseYear ?? rawMetadata.year,
            'coverBytes': picture?.bytes,
            'coverMimeType': picture?.mimetype,
            'coverType': picture?.pictureType.name,
          };
        }
      }

      final metadata = audio_metadata.readMetadata(file, getImage: true);

      final picture = metadata.pictures.isNotEmpty
          ? metadata.pictures.first
          : null;

      return <String, Object?>{
        'title': metadata.title,
        'artist': metadata.artist,
        'album': metadata.album,
        'trackNumber': metadata.trackNumber,
        'trackTotal': metadata.trackTotal,
        'year': metadata.year?.year,
        'coverBytes': picture?.bytes,
        'coverMimeType': picture?.mimetype,
        'coverType': picture?.pictureType.name,
      };
    });

    return AudioTrackMetadata(
      title: data['title'] as String?,
      artist: data['artist'] as String?,
      album: data['album'] as String?,
      trackNumber: normalizePositiveInteger(data['trackNumber']),
      trackTotal: normalizePositiveInteger(data['trackTotal']),
      year: normalizePositiveInteger(data['year']),
      coverBytes: data['coverBytes'] as Uint8List?,
      coverMimeType: data['coverMimeType'] as String?,
      coverType: data['coverType'] as String?,
    );
  }
}
