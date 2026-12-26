import 'package:on_audio_query/on_audio_query.dart' as oaq;

class Album {
  final int id;
  final String album;
  final String artist;
  final int numOfSongs;

  const Album({
    required this.id,
    required this.album,
    required this.artist,
    required this.numOfSongs,
  });

  factory Album.fromAudioQuery(oaq.AlbumModel album) {
    return Album(
      id: album.id,
      album: album.album.trim().isNotEmpty ? album.album : 'Unknown Album',
      artist: (album.artist ?? '').trim().isNotEmpty ? album.artist! : 'Unknown Artist',
      numOfSongs: album.numOfSongs,
    );
  }
}
