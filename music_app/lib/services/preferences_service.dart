import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_colors.dart';
import '../utils/audio_sort_type.dart';

class PreferencesService {
  static final PreferencesService instance = PreferencesService._internal();
  SharedPreferences? _prefs;

  PreferencesService._internal();

  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  static const String _keyAccentTheme = 'accent_theme';
  static const String _keyFilterShortAudio = 'filter_short_audio';
  static const String _keyMinDurationSeconds = 'min_duration_seconds';
  static const String _keySortType = 'sort_type';
  static const String _keyLastSongId = 'last_song_id';
  static const String _keyLastPositionMs = 'last_position_ms';

  Future<AccentTheme> getAccentTheme() async {
    final p = await prefs;
    final index = p.getInt(_keyAccentTheme) ?? 0;
    if (index >= 0 && index < AccentTheme.values.length) {
      return AccentTheme.values[index];
    }
    return AccentTheme.cyanEmerald;
  }

  Future<void> setAccentTheme(AccentTheme theme) async {
    final p = await prefs;
    await p.setInt(_keyAccentTheme, theme.index);
  }

  Future<bool> getFilterShortAudio() async {
    final p = await prefs;
    return p.getBool(_keyFilterShortAudio) ?? true;
  }

  Future<void> setFilterShortAudio(bool filter) async {
    final p = await prefs;
    await p.setBool(_keyFilterShortAudio, filter);
  }

  Future<int> getMinDurationSeconds() async {
    final p = await prefs;
    return p.getInt(_keyMinDurationSeconds) ?? 15; // default 15s filter
  }

  Future<void> setMinDurationSeconds(int seconds) async {
    final p = await prefs;
    await p.setInt(_keyMinDurationSeconds, seconds);
  }

  Future<AudioSortType> getSortType() async {
    final p = await prefs;
    final index = p.getInt(_keySortType) ?? 0;
    if (index >= 0 && index < AudioSortType.values.length) {
      return AudioSortType.values[index];
    }
    return AudioSortType.titleAsc;
  }

  Future<void> setSortType(AudioSortType sortType) async {
    final p = await prefs;
    await p.setInt(_keySortType, sortType.index);
  }

  Future<int?> getLastSongId() async {
    final p = await prefs;
    return p.getInt(_keyLastSongId);
  }

  Future<int?> getLastPositionMs() async {
    final p = await prefs;
    return p.getInt(_keyLastPositionMs);
  }

  Future<void> saveLastPlayback(int songId, int positionMs) async {
    final p = await prefs;
    await p.setInt(_keyLastSongId, songId);
    await p.setInt(_keyLastPositionMs, positionMs);
  }
}
