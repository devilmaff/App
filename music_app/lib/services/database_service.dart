import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/playlist_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  static Database? _database;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'vibetune_offline.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Table for Favorites
        await db.execute('''
          CREATE TABLE favorites (
            song_id INTEGER PRIMARY KEY,
            date_added INTEGER NOT NULL
          )
        ''');

        // Table for Listening History & Play counts
        await db.execute('''
          CREATE TABLE history (
            song_id INTEGER PRIMARY KEY,
            played_at INTEGER NOT NULL,
            play_count INTEGER NOT NULL DEFAULT 1
          )
        ''');

        // Table for Custom Playlists
        await db.execute('''
          CREATE TABLE playlists (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            created_at INTEGER NOT NULL
          )
        ''');

        // Table for Playlist Tracks
        await db.execute('''
          CREATE TABLE playlist_songs (
            playlist_id INTEGER NOT NULL,
            song_id INTEGER NOT NULL,
            sort_order INTEGER NOT NULL,
            PRIMARY KEY (playlist_id, song_id),
            FOREIGN KEY (playlist_id) REFERENCES playlists (id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  // ==================== FAVORITES ====================

  Future<Set<int>> getFavoriteSongIds() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'favorites',
      orderBy: 'date_added DESC',
    );
    return maps.map((row) => row['song_id'] as int).toSet();
  }

  Future<bool> toggleFavorite(int songId) async {
    final db = await database;
    final existing = await db.query(
      'favorites',
      where: 'song_id = ?',
      whereArgs: [songId],
    );

    if (existing.isEmpty) {
      await db.insert('favorites', {
        'song_id': songId,
        'date_added': DateTime.now().millisecondsSinceEpoch,
      });
      return true;
    } else {
      await db.delete(
        'favorites',
        where: 'song_id = ?',
        whereArgs: [songId],
      );
      return false;
    }
  }

  Future<bool> isFavorite(int songId) async {
    final db = await database;
    final res = await db.query(
      'favorites',
      where: 'song_id = ?',
      whereArgs: [songId],
    );
    return res.isNotEmpty;
  }

  Future<void> clearFavorites() async {
    final db = await database;
    await db.delete('favorites');
  }

  // ==================== HISTORY ====================

  Future<void> recordSongPlay(int songId) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;

    final existing = await db.query(
      'history',
      where: 'song_id = ?',
      whereArgs: [songId],
    );

    if (existing.isEmpty) {
      await db.insert('history', {
        'song_id': songId,
        'played_at': now,
        'play_count': 1,
      });
    } else {
      final currentCount = (existing.first['play_count'] as int?) ?? 1;
      await db.update(
        'history',
        {
          'played_at': now,
          'play_count': currentCount + 1,
        },
        where: 'song_id = ?',
        whereArgs: [songId],
      );
    }
  }

  Future<List<int>> getRecentlyPlayedSongIds({int limit = 30}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'history',
      orderBy: 'played_at DESC',
      limit: limit,
    );
    return maps.map((row) => row['song_id'] as int).toList();
  }

  Future<List<int>> getMostPlayedSongIds({int limit = 30}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'history',
      orderBy: 'play_count DESC, played_at DESC',
      limit: limit,
    );
    return maps.map((row) => row['song_id'] as int).toList();
  }

  Future<void> clearHistory() async {
    final db = await database;
    await db.delete('history');
  }

  // ==================== PLAYLISTS ====================

  Future<int> createPlaylist(String name) async {
    final db = await database;
    return await db.insert('playlists', {
      'name': name.trim(),
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<Playlist>> getPlaylists() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT p.id, p.name, p.created_at, COUNT(ps.song_id) as song_count
      FROM playlists p
      LEFT JOIN playlist_songs ps ON p.id = ps.playlist_id
      GROUP BY p.id
      ORDER BY p.created_at DESC
    ''');

    return maps.map((row) {
      return Playlist(
        id: row['id'] as int,
        name: row['name'] as String,
        createdAt: row['created_at'] as int,
        songCount: (row['song_count'] as num?)?.toInt() ?? 0,
      );
    }).toList();
  }

  Future<void> renamePlaylist(int playlistId, String newName) async {
    final db = await database;
    await db.update(
      'playlists',
      {'name': newName.trim()},
      where: 'id = ?',
      whereArgs: [playlistId],
    );
  }

  Future<void> deletePlaylist(int playlistId) async {
    final db = await database;
    await db.delete('playlist_songs', where: 'playlist_id = ?', whereArgs: [playlistId]);
    await db.delete('playlists', where: 'id = ?', whereArgs: [playlistId]);
  }

  Future<void> addSongToPlaylist(int playlistId, int songId) async {
    final db = await database;
    // Check maximum sort order
    final countRes = await db.rawQuery(
      'SELECT MAX(sort_order) as max_order FROM playlist_songs WHERE playlist_id = ?',
      [playlistId],
    );
    final maxOrder = (countRes.first['max_order'] as int?) ?? 0;

    await db.insert(
      'playlist_songs',
      {
        'playlist_id': playlistId,
        'song_id': songId,
        'sort_order': maxOrder + 1,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeSongFromPlaylist(int playlistId, int songId) async {
    final db = await database;
    await db.delete(
      'playlist_songs',
      where: 'playlist_id = ? AND song_id = ?',
      whereArgs: [playlistId, songId],
    );
  }

  Future<List<int>> getPlaylistSongIds(int playlistId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'playlist_songs',
      columns: ['song_id'],
      where: 'playlist_id = ?',
      whereArgs: [playlistId],
      orderBy: 'sort_order ASC',
    );
    return maps.map((row) => row['song_id'] as int).toList();
  }
}
