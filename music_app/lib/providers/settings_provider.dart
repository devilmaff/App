import 'dart:async';
import 'package:flutter/material.dart';
import '../services/preferences_service.dart';
import '../theme/app_colors.dart';
import 'player_provider.dart';

class SettingsProvider extends ChangeNotifier {
  final PreferencesService _prefsService = PreferencesService.instance;

  AccentTheme _accentTheme = AccentTheme.cyanEmerald;
  bool _filterShortAudio = true;
  int _minDurationSeconds = 15;

  Timer? _sleepTimer;
  DateTime? _sleepTimerEndTime;

  AccentTheme get accentTheme => _accentTheme;
  bool get filterShortAudio => _filterShortAudio;
  int get minDurationSeconds => _minDurationSeconds;
  bool get isSleepTimerActive => _sleepTimer != null && _sleepTimer!.isActive;
  Duration? get remainingSleepTime {
    if (_sleepTimerEndTime == null) return null;
    final diff = _sleepTimerEndTime!.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _accentTheme = await _prefsService.getAccentTheme();
    _filterShortAudio = await _prefsService.getFilterShortAudio();
    _minDurationSeconds = await _prefsService.getMinDurationSeconds();
    notifyListeners();
  }

  Future<void> setAccentTheme(AccentTheme theme) async {
    _accentTheme = theme;
    await _prefsService.setAccentTheme(theme);
    notifyListeners();
  }

  Future<void> setFilterShortAudio(bool filter) async {
    _filterShortAudio = filter;
    await _prefsService.setFilterShortAudio(filter);
    notifyListeners();
  }

  Future<void> setMinDurationSeconds(int seconds) async {
    _minDurationSeconds = seconds;
    await _prefsService.setMinDurationSeconds(seconds);
    notifyListeners();
  }

  void startSleepTimer(Duration duration, PlayerProvider playerProvider) {
    cancelSleepTimer();
    _sleepTimerEndTime = DateTime.now().add(duration);
    _sleepTimer = Timer(duration, () {
      playerProvider.playPause();
      cancelSleepTimer();
    });
    notifyListeners();
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepTimerEndTime = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    super.dispose();
  }
}
