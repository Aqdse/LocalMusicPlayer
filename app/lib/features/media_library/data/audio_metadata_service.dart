import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:audio_metadata_reader/audio_metadata_reader.dart'
    as audio_metadata;

import '../core/audio_metadata_reader.dart';
import '../domain/audio_track_metadata.dart';

class AudioMetadataService implements AudioMetadataReader {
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
            'durationMs': rawMetadata.duration?.inMilliseconds,
            'bitrate': rawMetadata.bitrate,
            'sampleRate': rawMetadata.samplerate,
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
        'durationMs': metadata.duration?.inMilliseconds,
        'bitrate': metadata.bitrate,
        'sampleRate': metadata.sampleRate,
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
      durationMs: data['durationMs'] as int?,
      bitrate: data['bitrate'] as int?,
      sampleRate: data['sampleRate'] as int?,
      trackNumber: data['trackNumber'] as int?,
      trackTotal: data['trackTotal'] as int?,
      year: data['year'] as int?,
      coverBytes: data['coverBytes'] as Uint8List?,
      coverMimeType: data['coverMimeType'] as String?,
      coverType: data['coverType'] as String?,
    );
  }
}
