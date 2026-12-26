import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/song_model.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_colors.dart';
import '../utils/format_duration.dart';
import '../widgets/playback_controls.dart';
import '../widgets/queue_bottom_sheet.dart';
import '../widgets/song_artwork_widget.dart';
import '../widgets/add_to_playlist_dialog.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  @override
  Widget build(BuildContext context) {
    final song = context.select<PlayerProvider, Song?>((p) => p.currentSong);

    if (song == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
      return const Scaffold(body: SizedBox.shrink());
    }

    final isFav = context.select<PlaylistProvider, bool>((p) => p.isFavorite(song.id));
    final speed = context.select<PlayerProvider, double>((p) => p.speed);
    final volume = context.select<PlayerProvider, double>((p) => p.volume);
    final queueCount = context.select<PlayerProvider, int>((p) => p.queue.length);
    final isSleepActive = context.select<SettingsProvider, bool>((s) => s.isSleepTimerActive);
    final remainingSleep = context.select<SettingsProvider, Duration?>((s) => s.remainingSleepTime);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Column(
                    children: [
                      const Text(
                        'PLAYING FROM DEVICE',
                        style: TextStyle(
                          fontSize: 10,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        song.album,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_vert_rounded),
                    onPressed: () {
                      _showMoreOptions(context, song);
                    },
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Large Glowing Album Artwork (Keyed and isolated so it never flickers)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 320, maxHeight: 320),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryCyan.withValues(alpha: 0.25),
                          blurRadius: 36,
                          spreadRadius: 2,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: SongArtworkWidget(
                      key: ValueKey('player_large_${song.id}'),
                      id: song.id,
                      size: 320,
                      borderRadius: 24,
                    ),
                  ),
                ),
              ),
            ),

            const Spacer(),

            // Song Info (Title, Artist, and Favorite)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          song.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          song.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: isFav ? AppColors.favoriteRed : AppColors.textMuted,
                      size: 28,
                    ),
                    onPressed: () {
                      context.read<PlaylistProvider>().toggleFavorite(song.id);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Isolated Progress Slider (Only this widget updates during playback)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: _PlayerProgressBar(),
            ),

            const SizedBox(height: 12),

            // Playback Controls
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: PlaybackControls(),
            ),

            const SizedBox(height: 16),

            // Bottom Actions (Speed, Volume, Queue, Sleep Timer)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Playback Speed
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      backgroundColor: AppColors.surfaceLight.withValues(alpha: 0.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    icon: const Icon(Icons.speed_rounded, size: 16, color: AppColors.primaryCyan),
                    label: Text(
                      '${speed}x',
                      style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      _showSpeedDialog(context, context.read<PlayerProvider>());
                    },
                  ),

                  // Sleep Timer badge if active
                  if (isSleepActive)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryCyan.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primaryCyan.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.timer_rounded, size: 14, color: AppColors.primaryCyan),
                          const SizedBox(width: 4),
                          Text(
                            formatDuration(remainingSleep),
                            style: const TextStyle(fontSize: 11, color: AppColors.primaryCyan, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),

                  // Volume Controls
                  IconButton(
                    icon: Icon(
                      volume == 0 ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () {
                      _showVolumeBottomSheet(context, context.read<PlayerProvider>());
                    },
                  ),

                  // Queue Button
                  IconButton(
                    icon: Badge(
                      label: Text('$queueCount'),
                      backgroundColor: AppColors.primaryCyan,
                      textColor: Colors.black,
                      child: const Icon(Icons.queue_music_rounded, color: AppColors.textPrimary),
                    ),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (ctx) => const QueueBottomSheet(),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showSpeedDialog(BuildContext context, PlayerProvider playerProvider) {
    const speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Playback Speed'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: speeds.map((spd) {
            final isSelected = playerProvider.speed == spd;
            return ListTile(
              title: Text(
                '${spd}x',
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? AppColors.primaryCyan : AppColors.textPrimary,
                ),
              ),
              leading: Icon(
                isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: isSelected ? AppColors.primaryCyan : AppColors.textMuted,
              ),
              onTap: () {
                playerProvider.setSpeed(spd);
                Navigator.pop(ctx);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showVolumeBottomSheet(BuildContext context, PlayerProvider playerProvider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Audio Output Volume', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.volume_mute_rounded),
                      onPressed: () {
                        playerProvider.setVolume(0.0);
                        setSheetState(() {});
                      },
                    ),
                    Expanded(
                      child: Slider(
                        value: playerProvider.volume,
                        min: 0.0,
                        max: 1.0,
                        activeColor: AppColors.primaryCyan,
                        onChanged: (val) {
                          playerProvider.setVolume(val);
                          setSheetState(() {});
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.volume_up_rounded),
                      onPressed: () {
                        playerProvider.setVolume(1.0);
                        setSheetState(() {});
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showMoreOptions(BuildContext context, Song song) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.playlist_add_rounded, color: AppColors.primaryCyan),
                title: const Text('Add to Playlist'),
                onTap: () {
                  Navigator.pop(ctx);
                  showDialog(
                    context: context,
                    builder: (dCtx) => AddToPlaylistDialog(song: song),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.timer_outlined, color: AppColors.textPrimary),
                title: const Text('Set Sleep Timer'),
                onTap: () {
                  Navigator.pop(ctx);
                  _showSleepTimerPicker(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSleepTimerPicker(BuildContext context) {
    final settingsProvider = context.read<SettingsProvider>();
    final playerProvider = context.read<PlayerProvider>();

    final minutes = [15, 30, 45, 60, 90];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sleep Timer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (settingsProvider.isSleepTimerActive)
              ListTile(
                leading: const Icon(Icons.cancel_rounded, color: AppColors.favoriteRed),
                title: const Text('Turn Off Timer'),
                onTap: () {
                  settingsProvider.cancelSleepTimer();
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Sleep timer cancelled')),
                  );
                },
              ),
            ...minutes.map((min) {
              return ListTile(
                title: Text('$min minutes'),
                onTap: () {
                  settingsProvider.startSleepTimer(Duration(minutes: min), playerProvider);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Sleep timer set for $min minutes')),
                  );
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}

/// Dedicated Progress Bar widget that isolates rebuilding exclusively to the scrubber
class _PlayerProgressBar extends StatefulWidget {
  const _PlayerProgressBar();

  @override
  State<_PlayerProgressBar> createState() => _PlayerProgressBarState();
}

class _PlayerProgressBarState extends State<_PlayerProgressBar> {
  double _dragPosition = -1;

  @override
  Widget build(BuildContext context) {
    final pos = context.select<PlayerProvider, Duration>((p) => p.position);
    final dur = context.select<PlayerProvider, Duration>((p) => p.duration);

    final currentPos = _dragPosition >= 0
        ? Duration(milliseconds: _dragPosition.toInt())
        : pos;

    final maxVal = dur.inMilliseconds > 0 ? dur.inMilliseconds.toDouble() : 1.0;
    final sliderVal = currentPos.inMilliseconds.toDouble().clamp(0.0, maxVal);

    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            trackHeight: 4,
            activeTrackColor: AppColors.primaryCyan,
            inactiveTrackColor: Colors.white.withValues(alpha: 0.15),
          ),
          child: Slider(
            value: sliderVal,
            min: 0.0,
            max: maxVal,
            onChanged: (val) {
              setState(() {
                _dragPosition = val;
              });
            },
            onChangeEnd: (val) {
              context.read<PlayerProvider>().seek(Duration(milliseconds: val.toInt()));
              setState(() {
                _dragPosition = -1;
              });
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                formatDuration(currentPos),
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              Text(
                formatDuration(dur),
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
