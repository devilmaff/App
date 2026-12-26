import 'package:flutter/material.dart';
import '../models/song_model.dart';
import '../models/album_model.dart';
import '../models/artist_model.dart';
import '../services/music_scanner_service.dart';
import '../services/preferences_service.dart';
import '../utils/audio_sort_type.dart';

class MusicProvider extends ChangeNotifier {
  final MusicScannerService _scannerService = MusicScannerService();
  final PreferencesService _prefsService = PreferencesService.instance;

  List<Song> _allSongs = [];
  List<Song> _filteredSongs = [];
  List<Album> _albums = [];
  List<Artist> _artists = [];

  bool _isLoading = false;
  bool _hasPermission = false;
  String? _errorMessage;
  AudioSortType _sortType = AudioSortType.titleAsc;
  bool _filterShortAudio = true;
  int _minDurationSeconds = 15;

  List<Song> get songs => _filteredSongs;
  List<Album> get albums => _albums;
  List<Artist> get artists => _artists;
  bool get isLoading => _isLoading;
  bool get hasPermission => _hasPermission;
  String? get errorMessage => _errorMessage;
  AudioSortType get sortType => _sortType;
  bool get filterShortAudio => _filterShortAudio;
  int get totalSongsCount => _filteredSongs.length;

  MusicScannerService get scannerService => _scannerService;

  MusicProvider() {
    _loadPreferencesAndScan();
  }

  Future<void> _loadPreferencesAndScan() async {
    _sortType = await _prefsService.getSortType();
    _filterShortAudio = await _prefsService.getFilterShortAudio();
    _minDurationSeconds = await _prefsService.getMinDurationSeconds();
    await checkPermissionAndScan();
  }

  Future<void> checkPermissionAndScan() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _hasPermission = await _scannerService.checkPermission();
    if (_hasPermission) {
      await _loadLibrary();
    } else {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> requestPermission() async {
    _isLoading = true;
    notifyListeners();

    _hasPermission = await _scannerService.requestPermission();
    if (_hasPermission) {
      await _loadLibrary();
      return true;
    } else {
      _isLoading = false;
      _errorMessage = 'Storage permission is required to play local songs.';
      notifyListeners();
      return false;
    }
  }

  Future<void> rescanLibrary() async {
    _isLoading = true;
    notifyListeners();
    await _loadLibrary();
  }

  Future<void> _loadLibrary() async {
    try {
      final minMs = _filterShortAudio ? (_minDurationSeconds * 1000) : 0;
      final results = await Future.wait([
        _scannerService.scanSongs(minDurationMs: minMs),
        _scannerService.scanAlbums(),
        _scannerService.scanArtists(),
      ]);

      _allSongs = results[0] as List<Song>;
      _albums = results[1] as List<Album>;
      _artists = results[2] as List<Artist>;

      _applySorting();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to scan device music: $e';
      notifyListeners();
    }
  }

  void setSortType(AudioSortType sort) {
    _sortType = sort;
    _prefsService.setSortType(sort);
    _applySorting();
    notifyListeners();
  }

  void _applySorting() {
    final list = List<Song>.from(_allSongs);
    switch (_sortType) {
      case AudioSortType.titleAsc:
        list.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
      case AudioSortType.titleDesc:
        list.sort((a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()));
        break;
      case AudioSortType.artistAsc:
        list.sort((a, b) => a.artist.toLowerCase().compareTo(b.artist.toLowerCase()));
        break;
      case AudioSortType.dateAddedDesc:
        list.sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
        break;
      case AudioSortType.durationDesc:
        list.sort((a, b) => b.duration.compareTo(a.duration));
        break;
      case AudioSortType.durationAsc:
        list.sort((a, b) => a.duration.compareTo(b.duration));
        break;
    }
    _filteredSongs = list;
  }

  Song? getSongById(int id) {
    try {
      return _allSongs.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Song> getSongsByAlbum(String album) {
    return _allSongs.where((s) => s.album.toLowerCase() == album.toLowerCase()).toList();
  }

  List<Song> getSongsByArtist(String artist) {
    return _allSongs.where((s) => s.artist.toLowerCase() == artist.toLowerCase()).toList();
  }

  List<Song> getRecentlyAdded({int limit = 10}) {
    final sorted = List<Song>.from(_allSongs)
      ..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
    return sorted.take(limit).toList();
  }

  /// Search across songs, artists, and albums
  Map<String, dynamic> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return {'songs': <Song>[], 'albums': <Album>[], 'artists': <Artist>[]};
    }

    final matchedSongs = _allSongs.where((s) =>
        s.title.toLowerCase().contains(q) ||
        s.artist.toLowerCase().contains(q) ||
        s.album.toLowerCase().contains(q)).toList();

    final matchedAlbums = _albums.where((a) =>
        a.album.toLowerCase().contains(q) ||
        a.artist.toLowerCase().contains(q)).toList();

    final matchedArtists = _artists.where((art) =>
        art.artist.toLowerCase().contains(q)).toList();

    return {
      'songs': matchedSongs,
      'albums': matchedAlbums,
      'artists': matchedArtists,
    };
  }
}
