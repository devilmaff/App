import 'package:flutter/material.dart';
import '../models/playlist_model.dart';
import '../models/song_model.dart';
import '../services/database_service.dart';
import 'music_provider.dart';

class PlaylistProvider extends ChangeNotifier {
  final DatabaseService _dbService = DatabaseService.instance;

  List<Playlist> _playlists = [];
  Set<int> _favoriteIds = {};
  List<int> _recentlyPlayedIds = [];
  List<int> _mostPlayedIds = [];
  bool _isLoading = false;

  List<Playlist> get playlists => _playlists;
  Set<int> get favoriteIds => _favoriteIds;
  List<int> get recentlyPlayedIds => _recentlyPlayedIds;
  List<int> get mostPlayedIds => _mostPlayedIds;
  bool get isLoading => _isLoading;

  PlaylistProvider() {
    refreshAll();
  }

  Future<void> refreshAll() async {
    _isLoading = true;
    notifyListeners();

    await Future.wait([
      _loadPlaylists(),
      _loadFavorites(),
      _loadHistory(),
    ]);

    _isLoading = false;
    notifyListeners();
  }

  // ==================== PLAYLISTS ====================

  Future<void> _loadPlaylists() async {
    _playlists = await _dbService.getPlaylists();
  }

  Future<int> createPlaylist(String name) async {
    final id = await _dbService.createPlaylist(name);
    await _loadPlaylists();
    notifyListeners();
    return id;
  }

  Future<void> renamePlaylist(int playlistId, String newName) async {
    await _dbService.renamePlaylist(playlistId, newName);
    await _loadPlaylists();
    notifyListeners();
  }

  Future<void> deletePlaylist(int playlistId) async {
    await _dbService.deletePlaylist(playlistId);
    await _loadPlaylists();
    notifyListeners();
  }

  Future<void> addSongToPlaylist(int playlistId, int songId) async {
    await _dbService.addSongToPlaylist(playlistId, songId);
    await _loadPlaylists();
    notifyListeners();
  }

  Future<void> removeSongFromPlaylist(int playlistId, int songId) async {
    await _dbService.removeSongFromPlaylist(playlistId, songId);
    await _loadPlaylists();
    notifyListeners();
  }

  Future<List<Song>> getPlaylistSongs(int playlistId, MusicProvider musicProvider) async {
    final ids = await _dbService.getPlaylistSongIds(playlistId);
    final songs = <Song>[];
    for (final id in ids) {
      final song = musicProvider.getSongById(id);
      if (song != null) {
        songs.add(song);
      }
    }
    return songs;
  }

  // ==================== FAVORITES ====================

  Future<void> _loadFavorites() async {
    _favoriteIds = await _dbService.getFavoriteSongIds();
  }

  bool isFavorite(int songId) {
    return _favoriteIds.contains(songId);
  }

  Future<void> toggleFavorite(int songId) async {
    final added = await _dbService.toggleFavorite(songId);
    if (added) {
      _favoriteIds.add(songId);
    } else {
      _favoriteIds.remove(songId);
    }
    notifyListeners();
  }

  Future<void> clearFavorites() async {
    await _dbService.clearFavorites();
    _favoriteIds.clear();
    notifyListeners();
  }

  List<Song> getFavoriteSongs(MusicProvider musicProvider) {
    final list = <Song>[];
    for (final id in _favoriteIds) {
      final song = musicProvider.getSongById(id);
      if (song != null) {
        list.add(song);
      }
    }
    return list;
  }

  // ==================== HISTORY ====================

  Future<void> _loadHistory() async {
    _recentlyPlayedIds = await _dbService.getRecentlyPlayedSongIds();
    _mostPlayedIds = await _dbService.getMostPlayedSongIds();
  }

  Future<void> recordSongPlay(int songId) async {
    await _dbService.recordSongPlay(songId);
    // Update local list
    _recentlyPlayedIds.remove(songId);
    _recentlyPlayedIds.insert(0, songId);
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await _dbService.clearHistory();
    _recentlyPlayedIds.clear();
    _mostPlayedIds.clear();
    notifyListeners();
  }

  List<Song> getRecentlyPlayedSongs(MusicProvider musicProvider, {int limit = 15}) {
    final list = <Song>[];
    for (final id in _recentlyPlayedIds) {
      final song = musicProvider.getSongById(id);
      if (song != null) {
        list.add(song);
        if (list.length >= limit) break;
      }
    }
    return list;
  }

  List<Song> getMostPlayedSongs(MusicProvider musicProvider, {int limit = 15}) {
    final list = <Song>[];
    for (final id in _mostPlayedIds) {
      final song = musicProvider.getSongById(id);
      if (song != null) {
        list.add(song);
        if (list.length >= limit) break;
      }
    }
    return list;
  }
}
