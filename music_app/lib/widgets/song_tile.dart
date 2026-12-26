import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/song_model.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../theme/app_colors.dart';
import '../utils/format_duration.dart';
import 'song_artwork_widget.dart';
import 'add_to_playlist_dialog.dart';

class SongTile extends StatelessWidget {
  final Song song;
  final List<Song> queue;
  final int? index;
  final VoidCallback? onTap;
  final Widget? trailing;

  const SongTile({
    super.key,
    required this.song,
    required this.queue,
    this.index,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final isCurrent = context.select<PlayerProvider, bool>((p) => p.currentSong?.id == song.id);
    final isPlaying = context.select<PlayerProvider, bool>((p) => p.currentSong?.id == song.id && p.isPlaying);
    final isFav = context.select<PlaylistProvider, bool>((p) => p.isFavorite(song.id));

    return InkWell(
      onTap: onTap ??
          () {
            context.read<PlayerProvider>().playSong(song, queue, index: index);
          },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isCurrent ? AppColors.surfaceLight.withValues(alpha: 0.5) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SongArtworkWidget(
                  id: song.id,
                  size: 52,
                  borderRadius: 10,
                  glowColor: isCurrent ? AppColors.primaryCyan : null,
                ),
                if (isPlaying)
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.equalizer_rounded,
                      color: AppColors.primaryCyan,
                      size: 26,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                      color: isCurrent ? AppColors.primaryCyan : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          song.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const Text(
                        ' • ',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                      Text(
                        formatDurationMs(song.duration),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else ...[
              IconButton(
                icon: Icon(
                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: isFav ? AppColors.favoriteRed : AppColors.textMuted,
                  size: 20,
                ),
                onPressed: () {
                  context.read<PlaylistProvider>().toggleFavorite(song.id);
                },
                splashRadius: 20,
              ),
              IconButton(
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                onPressed: () {
                  _showOptionsSheet(
                    context,
                    song,
                    context.read<PlayerProvider>(),
                    context.read<PlaylistProvider>(),
                  );
                },
                splashRadius: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showOptionsSheet(
    BuildContext context,
    Song song,
    PlayerProvider playerProvider,
    PlaylistProvider playlistProvider,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final isFav = playlistProvider.isFavorite(song.id);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: SongArtworkWidget(id: song.id, size: 48, borderRadius: 8),
                  title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.playlist_play_rounded, color: AppColors.primaryCyan),
                  title: const Text('Play Next'),
                  onTap: () {
                    playerProvider.playNextInQueue(song);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Song will play next')),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.queue_music_rounded, color: AppColors.primaryEmerald),
                  title: const Text('Add to Queue'),
                  onTap: () {
                    playerProvider.addToQueue(song);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Added to queue')),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.playlist_add_rounded, color: AppColors.textPrimary),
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
                  leading: Icon(
                    isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: isFav ? AppColors.favoriteRed : AppColors.textSecondary,
                  ),
                  title: Text(isFav ? 'Remove from Favorites' : 'Add to Favorites'),
                  onTap: () {
                    playlistProvider.toggleFavorite(song.id);
                    Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded, color: AppColors.textSecondary),
                  title: const Text('Track Details'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showTrackDetailsDialog(context, song);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showTrackDetailsDialog(BuildContext context, Song song) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Track Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailRow('Title', song.title),
            _detailRow('Artist', song.artist),
            _detailRow('Album', song.album),
            _detailRow('Duration', formatDurationMs(song.duration)),
            _detailRow('Format', song.fileExtension.toUpperCase()),
            _detailRow('File Size', formatFileSize(song.size)),
            _detailRow('Storage Path', song.path),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: RichText(
        text: TextSpan(
          text: '$label: ',
          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 13),
          children: [
            TextSpan(
              text: value,
              style: const TextStyle(fontWeight: FontWeight.normal, color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
