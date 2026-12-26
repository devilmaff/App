import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/song_model.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../screens/player_screen.dart';
import '../theme/app_colors.dart';
import 'song_artwork_widget.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final song = context.select<PlayerProvider, Song?>((p) => p.currentSong);

    if (song == null) {
      return const SizedBox.shrink();
    }

    final isFav = context.select<PlaylistProvider, bool>((p) => p.isFavorite(song.id));
    final isPlaying = context.select<PlayerProvider, bool>((p) => p.isPlaying);
    final isBuffering = context.select<PlayerProvider, bool>((p) => p.isBuffering);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).push(
            PageRouteBuilder(
              pageBuilder: (context, anim1, anim2) => const PlayerScreen(),
              transitionsBuilder: (context, anim1, anim2, child) {
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 1),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic)),
                  child: child,
                );
              },
            ),
          );
        },
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity != null) {
            final player = context.read<PlayerProvider>();
            if (details.primaryVelocity! < -200) {
              player.skipToNext();
            } else if (details.primaryVelocity! > 200) {
              player.skipToPrevious();
            }
          }
        },
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.primaryCyan.withValues(alpha: 0.25),
              width: 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              children: [
                // Isolated mini progress bar at the bottom
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Selector<PlayerProvider, double>(
                    selector: (_, p) {
                      final dur = p.duration.inMilliseconds;
                      return (dur > 0) ? (p.position.inMilliseconds / dur).clamp(0.0, 1.0) : 0.0;
                    },
                    builder: (_, progress, __) => LinearProgressIndicator(
                      value: progress,
                      minHeight: 2.5,
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryCyan),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: [
                      // Artwork with stable ValueKey
                      SongArtworkWidget(
                        key: ValueKey('mini_${song.id}'),
                        id: song.id,
                        size: 46,
                        borderRadius: 8,
                        glowColor: AppColors.primaryCyan,
                      ),
                      const SizedBox(width: 12),
                      // Title & Artist
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              song.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              song.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Favorite button
                      IconButton(
                        icon: Icon(
                          isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: isFav ? AppColors.favoriteRed : AppColors.textMuted,
                          size: 22,
                        ),
                        onPressed: () {
                          context.read<PlaylistProvider>().toggleFavorite(song.id);
                        },
                        splashRadius: 20,
                      ),
                      // Play / Pause
                      IconButton(
                        icon: isBuffering
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primaryCyan,
                                ),
                              )
                            : Icon(
                                isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: AppColors.textPrimary,
                                size: 28,
                              ),
                        onPressed: () {
                          context.read<PlayerProvider>().playPause();
                        },
                        splashRadius: 22,
                      ),
                      // Next
                      IconButton(
                        icon: const Icon(
                          Icons.skip_next_rounded,
                          color: AppColors.textPrimary,
                          size: 24,
                        ),
                        onPressed: () {
                          context.read<PlayerProvider>().skipToNext();
                        },
                        splashRadius: 20,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
