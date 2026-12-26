import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song_model.dart';
import '../services/audio_player_service.dart';
import '../services/preferences_service.dart';
import 'playlist_provider.dart';

class PlayerProvider extends ChangeNotifier {
  final AudioPlayerService _audioService = AudioPlayerService();
  final PreferencesService _prefsService = PreferencesService.instance;

  PlaylistProvider? _playlistProvider;

  Song? _currentSong;
  List<Song> _queue = [];
  int _currentIndex = 0;
  bool _isPlaying = false;
  bool _isBuffering = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _isShuffle = false;
  LoopMode _loopMode = LoopMode.off;
  double _speed = 1.0;
  double _volume = 1.0;

  final List<StreamSubscription> _subscriptions = [];

  Song? get currentSong => _currentSong;
  List<Song> get queue => _queue;
  int get currentIndex => _currentIndex;
  bool get isPlaying => _isPlaying;
  bool get isBuffering => _isBuffering;
  Duration get position => _position;
  Duration get duration => _duration;
  bool get isShuffle => _isShuffle;
  LoopMode get loopMode => _loopMode;
  double get speed => _speed;
  double get volume => _volume;
  bool get hasActiveTrack => _currentSong != null;

  AudioPlayerService get audioService => _audioService;

  PlayerProvider() {
    _initSubscriptions();
  }

  void updatePlaylistProvider(PlaylistProvider playlistProvider) {
    _playlistProvider = playlistProvider;
  }

  void _initSubscriptions() {
    _subscriptions.add(_audioService.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      _isBuffering = state.processingState == ProcessingState.buffering ||
          state.processingState == ProcessingState.loading;
      notifyListeners();
    }));

    _subscriptions.add(_audioService.positionStream.listen((pos) {
      _position = pos;
      notifyListeners();
    }));

    _subscriptions.add(_audioService.durationStream.listen((dur) {
      if (dur != null) {
        _duration = dur;
        notifyListeners();
      }
    }));

    _subscriptions.add(_audioService.currentIndexStream.listen((index) {
      if (index != null && index >= 0 && index < _queue.length) {
        _currentIndex = index;
        _currentSong = _queue[index];
        _duration = Duration(milliseconds: _currentSong!.duration);
        _onSongChanged(_currentSong!);
        notifyListeners();
      }
    }));

    _subscriptions.add(_audioService.shuffleModeEnabledStream.listen((shuffled) {
      _isShuffle = shuffled;
      notifyListeners();
    }));

    _subscriptions.add(_audioService.loopModeStream.listen((loop) {
      _loopMode = loop;
      notifyListeners();
    }));

    _subscriptions.add(_audioService.speedStream.listen((spd) {
      _speed = spd;
      notifyListeners();
    }));

    _subscriptions.add(_audioService.volumeStream.listen((vol) {
      _volume = vol;
      notifyListeners();
    }));
  }

  void _onSongChanged(Song song) {
    _playlistProvider?.recordSongPlay(song.id);
    _prefsService.saveLastPlayback(song.id, _position.inMilliseconds);
  }

  /// Play a specific song within a given queue
  Future<void> playSong(Song song, List<Song> songQueue, {int? index}) async {
    _queue = List.from(songQueue);
    final targetIndex = index ?? _queue.indexWhere((s) => s.id == song.id);
    _currentIndex = targetIndex >= 0 ? targetIndex : 0;
    _currentSong = _queue.isNotEmpty ? _queue[_currentIndex] : song;
    _duration = Duration(milliseconds: _currentSong!.duration);
    notifyListeners();

    await _audioService.setQueue(_queue, initialIndex: _currentIndex, autoPlay: true);
  }

  /// Play all songs from a list, optionally shuffled
  Future<void> playAll(List<Song> songs, {bool shuffle = false}) async {
    if (songs.isEmpty) return;
    final list = List<Song>.from(songs);
    if (shuffle) {
      list.shuffle();
    }
    await playSong(list.first, list, index: 0);
  }

  Future<void> playPause() async {
    if (_currentSong == null && _queue.isNotEmpty) {
      await playSong(_queue.first, _queue, index: 0);
      return;
    }
    await _audioService.playPause();
  }

  Future<void> seek(Duration pos) async {
    await _audioService.seek(pos);
  }

  Future<void> skipToNext() async {
    await _audioService.seekToNext();
  }

  Future<void> skipToPrevious() async {
    await _audioService.seekToPrevious();
  }

  Future<void> toggleShuffle() async {
    await _audioService.toggleShuffle();
  }

  Future<void> toggleLoopMode() async {
    await _audioService.toggleLoopMode();
  }

  Future<void> setSpeed(double spd) async {
    await _audioService.setSpeed(spd);
  }

  Future<void> setVolume(double vol) async {
    await _audioService.setVolume(vol);
  }

  Future<void> addToQueue(Song song) async {
    _queue.add(song);
    await _audioService.addToQueue(song);
    notifyListeners();
  }

  Future<void> playNextInQueue(Song song) async {
    final nextIdx = _currentIndex + 1;
    _queue.insert(nextIdx, song);
    await _audioService.playNextInQueue(song);
    notifyListeners();
  }

  Future<void> removeFromQueue(int index) async {
    if (index >= 0 && index < _queue.length) {
      _queue.removeAt(index);
      await _audioService.removeFromQueue(index);
      notifyListeners();
    }
  }

  Future<void> reorderQueue(int oldIndex, int newIndex) async {
    if (oldIndex >= 0 && oldIndex < _queue.length && newIndex >= 0 && newIndex <= _queue.length) {
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final item = _queue.removeAt(oldIndex);
      _queue.insert(newIndex, item);
      await _audioService.reorderQueue(oldIndex, newIndex);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _audioService.dispose();
    super.dispose();
  }
}
