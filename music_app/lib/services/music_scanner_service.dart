import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:on_audio_query/on_audio_query.dart' as oaq;
import '../models/song_model.dart';
import '../models/album_model.dart';
import '../models/artist_model.dart';

class MusicScannerService {
  final oaq.OnAudioQuery _audioQuery = oaq.OnAudioQuery();

  oaq.OnAudioQuery get audioQuery => _audioQuery;

  /// Check whether audio storage permission is granted
  Future<bool> checkPermission() async {
    if (kIsWeb) return true;

    if (Platform.isAndroid) {
      return await _audioQuery.permissionsStatus();
    }
    return true;
  }

  /// Request permissions for audio access
  Future<bool> requestPermission() async {
    if (kIsWeb) return true;

    if (Platform.isAndroid) {
      return await _audioQuery.permissionsRequest();
    }
    return true;
  }

  /// Query all music tracks from device storage
  Future<List<Song>> scanSongs({int minDurationMs = 15000}) async {
    try {
      final List<oaq.SongModel> rawSongs = await _audioQuery.querySongs(
        sortType: oaq.SongSortType.TITLE,
        orderType: oaq.OrderType.ASC_OR_SMALLER,
        uriType: oaq.UriType.EXTERNAL,
        ignoreCase: true,
      );

      final List<Song> songs = [];
      for (final raw in rawSongs) {
        // Skip ringtones, system alerts, or files that are too short
        final duration = raw.duration ?? 0;
        if (duration < minDurationMs && minDurationMs > 0) {
          continue;
        }

        // Must be music (isMusic == true or duration > 30s)
        if (raw.isMusic == false && duration < 30000) {
          continue;
        }

        // Skip non-audio files
        final ext = (raw.fileExtension).toLowerCase();
        if (ext.isNotEmpty &&
            !['mp3', 'm4a', 'aac', 'wav', 'flac', 'ogg', 'opus'].contains(ext)) {
          continue;
        }

        songs.add(Song.fromAudioQuery(raw));
      }

      return songs;
    } catch (e) {
      debugPrint('Error scanning songs: $e');
      return [];
    }
  }

  /// Query all albums from device storage
  Future<List<Album>> scanAlbums() async {
    try {
      final List<oaq.AlbumModel> rawAlbums = await _audioQuery.queryAlbums(
        sortType: oaq.AlbumSortType.ALBUM,
        orderType: oaq.OrderType.ASC_OR_SMALLER,
        uriType: oaq.UriType.EXTERNAL,
        ignoreCase: true,
      );

      return rawAlbums.map((raw) => Album.fromAudioQuery(raw)).toList();
    } catch (e) {
      debugPrint('Error scanning albums: $e');
      return [];
    }
  }

  /// Query all artists from device storage
  Future<List<Artist>> scanArtists() async {
    try {
      final List<oaq.ArtistModel> rawArtists = await _audioQuery.queryArtists(
        sortType: oaq.ArtistSortType.ARTIST,
        orderType: oaq.OrderType.ASC_OR_SMALLER,
        uriType: oaq.UriType.EXTERNAL,
        ignoreCase: true,
      );

      return rawArtists.map((raw) => Artist.fromAudioQuery(raw)).toList();
    } catch (e) {
      debugPrint('Error scanning artists: $e');
      return [];
    }
  }

  /// Query artwork raw bytes (Uint8List) for a given song or album
  Future<Uint8List?> getArtworkBytes(int id, {oaq.ArtworkType type = oaq.ArtworkType.AUDIO}) async {
    try {
      return await _audioQuery.queryArtwork(
        id,
        type,
        format: oaq.ArtworkFormat.JPEG,
        size: 500,
      );
    } catch (e) {
      return null;
    }
  }
}
