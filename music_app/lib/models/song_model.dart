import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart' as oaq;

class Song {
  final int id;
  final String title;
  final String artist;
  final String album;
  final int? albumId;
  final int? artistId;
  final int duration; // in milliseconds
  final String uri;
  final String path;
  final String displayName;
  final int size;
  final int dateAdded;
  final String fileExtension;

  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    this.albumId,
    this.artistId,
    required this.duration,
    required this.uri,
    required this.path,
    required this.displayName,
    required this.size,
    required this.dateAdded,
    required this.fileExtension,
  });

  /// Factory constructor to convert from on_audio_query's SongModel
  factory Song.fromAudioQuery(oaq.SongModel song) {
    String cleanTitle = song.title.trim();
    if (cleanTitle.isEmpty) cleanTitle = song.displayNameWOExt;
    if (cleanTitle.isEmpty) cleanTitle = 'Unknown Track';

    String cleanArtist = (song.artist ?? '').trim();
    if (cleanArtist.isEmpty || cleanArtist == '<unknown>') {
      cleanArtist = 'Unknown Artist';
    }

    String cleanAlbum = (song.album ?? '').trim();
    if (cleanAlbum.isEmpty || cleanAlbum == '<unknown>') {
      cleanAlbum = 'Unknown Album';
    }

    return Song(
      id: song.id,
      title: cleanTitle,
      artist: cleanArtist,
      album: cleanAlbum,
      albumId: song.albumId,
      artistId: song.artistId,
      duration: song.duration ?? 0,
      uri: song.uri ?? song.data,
      path: song.data,
      displayName: song.displayName,
      size: song.size,
      dateAdded: song.dateAdded ?? 0,
      fileExtension: song.fileExtension,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'albumId': albumId,
      'artistId': artistId,
      'duration': duration,
      'uri': uri,
      'path': path,
      'displayName': displayName,
      'size': size,
      'dateAdded': dateAdded,
      'fileExtension': fileExtension,
    };
  }

  factory Song.fromMap(Map<String, dynamic> map) {
    return Song(
      id: map['id'] as int,
      title: map['title'] as String? ?? 'Unknown Track',
      artist: map['artist'] as String? ?? 'Unknown Artist',
      album: map['album'] as String? ?? 'Unknown Album',
      albumId: map['albumId'] as int?,
      artistId: map['artistId'] as int?,
      duration: (map['duration'] as num?)?.toInt() ?? 0,
      uri: map['uri'] as String? ?? '',
      path: map['path'] as String? ?? '',
      displayName: map['displayName'] as String? ?? '',
      size: (map['size'] as num?)?.toInt() ?? 0,
      dateAdded: (map['dateAdded'] as num?)?.toInt() ?? 0,
      fileExtension: map['fileExtension'] as String? ?? 'mp3',
    );
  }

  MediaItem toMediaItem({Uri? artworkUri}) {
    return MediaItem(
      id: id.toString(),
      album: album,
      title: title,
      artist: artist,
      duration: Duration(milliseconds: duration),
      artUri: artworkUri,
      extras: {
        'path': path,
        'uri': uri,
        'songId': id,
      },
    );
  }

  AudioSource toAudioSource({Uri? artworkUri}) {
    // If uri is content:// or file path, parse appropriately
    final resolvedUri = uri.startsWith('content://') || uri.startsWith('file://')
        ? Uri.parse(uri)
        : Uri.file(path.isNotEmpty ? path : uri);

    return AudioSource.uri(
      resolvedUri,
      tag: toMediaItem(artworkUri: artworkUri),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Song && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
