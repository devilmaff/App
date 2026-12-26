import 'song_model.dart';

class Playlist {
  final int id;
  final String name;
  final int createdAt;
  final int songCount;
  final List<Song> songs;

  const Playlist({
    required this.id,
    required this.name,
    required this.createdAt,
    this.songCount = 0,
    this.songs = const [],
  });

  Playlist copyWith({
    int? id,
    String? name,
    int? createdAt,
    int? songCount,
    List<Song>? songs,
  }) {
    return Playlist(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      songCount: songCount ?? this.songCount,
      songs: songs ?? this.songs,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id == 0 ? null : id,
      'name': name,
      'createdAt': createdAt,
    };
  }

  factory Playlist.fromMap(Map<String, dynamic> map, {int songCount = 0, List<Song> songs = const []}) {
    return Playlist(
      id: map['id'] as int,
      name: map['name'] as String,
      createdAt: (map['createdAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      songCount: songCount,
      songs: songs,
    );
  }
}
