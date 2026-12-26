import 'package:on_audio_query/on_audio_query.dart' as oaq;

class Artist {
  final int id;
  final String artist;
  final int? numberOfTracks;
  final int? numberOfAlbums;

  const Artist({
    required this.id,
    required this.artist,
    this.numberOfTracks,
    this.numberOfAlbums,
  });

  factory Artist.fromAudioQuery(oaq.ArtistModel artist) {
    return Artist(
      id: artist.id,
      artist: artist.artist.trim().isNotEmpty ? artist.artist : 'Unknown Artist',
      numberOfTracks: artist.numberOfTracks,
      numberOfAlbums: artist.numberOfAlbums,
    );
  }
}
