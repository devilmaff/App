import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final musicProvider = context.watch<MusicProvider>();
    final playlistProvider = context.watch<PlaylistProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
        children: [
          // App Header
          Center(
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/logo/vibetune_icon.png',
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, st) => Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.music_note_rounded, color: Colors.black, size: 36),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'VibeTune',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                const Text(
                  'Offline Music Player • Version 1.0.0',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 1. Accent Theme Picker
          _buildSectionHeader('Appearance & Accent'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Primary Accent Color',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: AccentTheme.values.map((theme) {
                      final isSelected = settingsProvider.accentTheme == theme;
                      return GestureDetector(
                        onTap: () => settingsProvider.setAccentTheme(theme),
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            gradient: theme.gradient,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? Colors.white : Colors.transparent,
                              width: 2.5,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: theme.primaryColor.withValues(alpha: 0.6),
                                      blurRadius: 10,
                                      spreadRadius: 1,
                                    ),
                                  ]
                                : null,
                          ),
                          child: isSelected
                              ? const Center(
                                  child: Icon(Icons.check_rounded, color: Colors.black, size: 22),
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 2. Library & Storage
          _buildSectionHeader('Library & Scanner'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Filter short audio files'),
                  subtitle: const Text('Exclude ringtones and sounds shorter than 15s'),
                  activeTrackColor: AppColors.primaryCyan,
                  value: settingsProvider.filterShortAudio,
                  onChanged: (val) {
                    settingsProvider.setFilterShortAudio(val);
                    musicProvider.rescanLibrary();
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.sync_rounded, color: AppColors.primaryCyan),
                  title: const Text('Rescan Music Library'),
                  subtitle: Text(
                    '${musicProvider.songs.length} tracks • ${musicProvider.albums.length} albums • ${musicProvider.artists.length} artists',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    await musicProvider.rescanLibrary();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Music library rescan complete')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 3. Data & Privacy Management
          _buildSectionHeader('Data & Privacy'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.history_rounded, color: AppColors.textPrimary),
                  title: const Text('Clear Listening History'),
                  subtitle: const Text('Remove recently played and play counts'),
                  onTap: () => _confirmClearHistory(context, playlistProvider),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.favorite_border_rounded, color: AppColors.favoriteRed),
                  title: const Text('Clear Favorites'),
                  subtitle: const Text('Remove all tracks from favorites'),
                  onTap: () => _confirmClearFavorites(context, playlistProvider),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 4. About & Architecture
          _buildSectionHeader('About'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.offline_pin_rounded, color: AppColors.primaryEmerald),
                  title: const Text('100% Offline Architecture'),
                  subtitle: const Text('No internet permissions, cloud accounts, or tracking'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined, color: AppColors.textSecondary),
                  title: const Text('Privacy & Storage Notice'),
                  subtitle: const Text('Your playlists, favorites, and music stay solely on your device'),
                  onTap: () => _showPrivacyDialog(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  void _confirmClearHistory(BuildContext context, PlaylistProvider playlistProvider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Listening History?'),
        content: const Text('This will reset recently played songs and listening statistics.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.favoriteRed),
            onPressed: () async {
              await playlistProvider.clearHistory();
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Listening history cleared')),
                );
              }
            },
            child: const Text('Clear', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmClearFavorites(BuildContext context, PlaylistProvider playlistProvider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Favorites?'),
        content: const Text('Are you sure you want to remove all songs from your favorites?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.favoriteRed),
            onPressed: () async {
              await playlistProvider.clearFavorites();
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Favorites cleared')),
                );
              }
            },
            child: const Text('Clear', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Offline Privacy Promise'),
        content: const Text(
          'VibeTune is built strictly as an offline audio player.\n\n'
          '• We do NOT connect to any streaming API, Firebase, or external analytics.\n'
          '• We do NOT upload your audio library, listening habits, or device info.\n'
          '• All playlists and listening history are stored exclusively inside a local SQLite database on your device storage.\n'
          '• You can use VibeTune with zero network connectivity or in airplane mode.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Got it')),
        ],
      ),
    );
  }
}
