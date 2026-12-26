import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import '../models/song_model.dart';
import 'music_scanner_service.dart';

class AudioPlayerService {
  final AudioPlayer _player = AudioPlayer();
  final MusicScannerService _scannerService = MusicScannerService();

  // ignore: deprecated_member_use
  ConcatenatingAudioSource? _playlist;
  List<Song> _currentQueue = [];
  bool _isInitialized = false;

  AudioPlayer get player => _player;
  List<Song> get currentQueue => List.unmodifiable(_currentQueue);

  // Streams
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<int?> get currentIndexStream => _player.currentIndexStream;
  Stream<SequenceState?> get sequenceStateStream => _player.sequenceStateStream;
  Stream<bool> get shuffleModeEnabledStream => _player.shuffleModeEnabledStream;
  Stream<LoopMode> get loopModeStream => _player.loopModeStream;
  Stream<double> get speedStream => _player.speedStream;
  Stream<double> get volumeStream => _player.volumeStream;

  Future<void> initialize() async {
    if (_isInitialized) return;

    // Configure AudioSession for music playback with interruption handling
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());

    // Pause when headphones are unplugged
    session.becomingNoisyEventStream.listen((_) {
      debugPrint('[AudioPlayerService] Headphone unplugged: pausing audio');
      pause();
    });

    // Handle audio interruptions (e.g. phone call or navigation prompt)
    session.interruptionEventStream.listen((event) {
      if (event.begin) {
        switch (event.type) {
          case AudioInterruptionType.duck:
            _player.setVolume(max(0.2, _player.volume * 0.5));
            break;
          case AudioInterruptionType.pause:
          case AudioInterruptionType.unknown:
            pause();
            break;
        }
      } else {
        switch (event.type) {
          case AudioInterruptionType.duck:
            _player.setVolume(1.0);
            break;
          case AudioInterruptionType.pause:
            play();
            break;
          case AudioInterruptionType.unknown:
            break;
        }
      }
    });

    _isInitialized = true;
  }

  /// Cache artwork locally to provide URI to notification
  Future<Uri?> _getArtworkUriForSong(Song song) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final artFile = File('${tempDir.path}/vibetune_art_${song.id}.jpg');
      if (await artFile.exists()) {
        return artFile.uri;
      }

      final bytes = await _scannerService.getArtworkBytes(song.id);
      if (bytes != null && bytes.isNotEmpty) {
        await artFile.writeAsBytes(bytes);
        return artFile.uri;
      }
    } catch (e) {
      debugPrint('Failed to extract art for notification: $e');
    }
    return null;
  }

  /// Sets and plays a new queue of songs
  Future<void> setQueue(List<Song> songs, {int initialIndex = 0, bool autoPlay = true}) async {
    if (songs.isEmpty) return;
    await initialize();

    _currentQueue = List.from(songs);
    final audioSources = <AudioSource>[];

    for (final song in songs) {
      audioSources.add(song.toAudioSource());
    }

    // ignore: deprecated_member_use
    _playlist = ConcatenatingAudioSource(
      useLazyPreparation: true,
      shuffleOrder: DefaultShuffleOrder(),
      children: audioSources,
    );

    try {
      final safeIndex = (initialIndex >= 0 && initialIndex < songs.length) ? initialIndex : 0;
      await _player.setAudioSource(
        _playlist!,
        initialIndex: safeIndex,
        initialPosition: Duration.zero,
      );

      // Cache artwork asynchronously for the current song to ensure notification artwork
      _updateArtworkForSong(safeIndex);

      if (autoPlay) {
        await _player.play();
      }
    } catch (e) {
      debugPrint('[AudioPlayerService] Error setting audio source: $e');
    }
  }

  Future<void> _updateArtworkForSong(int index) async {
    if (index >= 0 && index < _currentQueue.length) {
      final song = _currentQueue[index];
      await _getArtworkUriForSong(song);
    }
  }

  Future<void> play() async {
    await _player.play();
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> playPause() async {
    if (_player.playing) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  Future<void> seekToNext() async {
    if (_player.hasNext) {
      await _player.seekToNext();
    } else {
      // Loop around if in loop all mode
      if (_player.loopMode == LoopMode.all && _currentQueue.isNotEmpty) {
        await _player.seek(Duration.zero, index: 0);
      }
    }
  }

  Future<void> seekToPrevious() async {
    // If we're more than 3 seconds in, restart the song
    if (_player.position.inSeconds > 3) {
      await _player.seek(Duration.zero);
    } else if (_player.hasPrevious) {
      await _player.seekToPrevious();
    } else {
      await _player.seek(Duration.zero);
    }
  }

  Future<void> toggleShuffle() async {
    final enable = !_player.shuffleModeEnabled;
    if (enable) {
      await _player.shuffle();
    }
    await _player.setShuffleModeEnabled(enable);
  }

  Future<void> toggleLoopMode() async {
    switch (_player.loopMode) {
      case LoopMode.off:
        await _player.setLoopMode(LoopMode.all);
        break;
      case LoopMode.all:
        await _player.setLoopMode(LoopMode.one);
        break;
      case LoopMode.one:
        await _player.setLoopMode(LoopMode.off);
        break;
    }
  }

  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
  }

  Future<void> setVolume(double volume) async {
    await _player.setVolume(volume.clamp(0.0, 1.0));
  }

  /// Add song to the end of the current queue
  Future<void> addToQueue(Song song) async {
    _currentQueue.add(song);
    if (_playlist != null) {
      await _playlist!.add(song.toAudioSource());
    } else {
      await setQueue([song], initialIndex: 0, autoPlay: false);
    }
  }

  /// Play song immediately after the currently playing song
  Future<void> playNextInQueue(Song song) async {
    if (_playlist != null && _player.currentIndex != null) {
      final insertIndex = _player.currentIndex! + 1;
      _currentQueue.insert(insertIndex, song);
      await _playlist!.insert(insertIndex, song.toAudioSource());
    } else {
      await addToQueue(song);
    }
  }

  /// Remove track from queue
  Future<void> removeFromQueue(int index) async {
    if (index >= 0 && index < _currentQueue.length && _playlist != null) {
      _currentQueue.removeAt(index);
      await _playlist!.removeAt(index);
    }
  }

  /// Reorder queue
  Future<void> reorderQueue(int oldIndex, int newIndex) async {
    if (_playlist != null &&
        oldIndex >= 0 &&
        oldIndex < _currentQueue.length &&
        newIndex >= 0 &&
        newIndex <= _currentQueue.length) {
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final song = _currentQueue.removeAt(oldIndex);
      _currentQueue.insert(newIndex, song);
      await _playlist!.move(oldIndex, newIndex);
    }
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
