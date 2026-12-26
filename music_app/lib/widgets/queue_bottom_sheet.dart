import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/player_provider.dart';
import '../theme/app_colors.dart';
import '../utils/format_duration.dart';
import 'song_artwork_widget.dart';

class QueueBottomSheet extends StatelessWidget {
  const QueueBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final playerProvider = context.watch<PlayerProvider>();
    final queue = playerProvider.queue;
    final currentIndex = playerProvider.currentIndex;

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textMuted.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Playback Queue',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '${queue.length} tracks in queue',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (queue.isEmpty)
            const Expanded(
              child: Center(
                child: Text(
                  'Queue is empty',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            Expanded(
              child: ReorderableListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: queue.length,
                onReorder: (oldIndex, newIndex) {
                  playerProvider.reorderQueue(oldIndex, newIndex);
                },
                itemBuilder: (context, index) {
                  final song = queue[index];
                  final isCurrent = index == currentIndex;

                  return Container(
                    key: ValueKey('${song.id}_$index'),
                    color: isCurrent
                        ? AppColors.surfaceLight.withValues(alpha: 0.6)
                        : Colors.transparent,
                    child: ListTile(
                      leading: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SongArtworkWidget(id: song.id, size: 44, borderRadius: 8),
                        ],
                      ),
                      title: Text(
                        song.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                          color: isCurrent ? AppColors.primaryCyan : AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        '${song.artist} • ${formatDurationMs(song.duration)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isCurrent)
                            const Padding(
                              padding: EdgeInsets.only(right: 8),
                              child: Icon(
                                Icons.equalizer_rounded,
                                color: AppColors.primaryCyan,
                                size: 20,
                              ),
                            ),
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline, color: AppColors.textMuted, size: 20),
                            onPressed: () {
                              playerProvider.removeFromQueue(index);
                            },
                          ),
                          const Icon(Icons.drag_handle_rounded, color: AppColors.textMuted),
                        ],
                      ),
                      onTap: () {
                        playerProvider.playSong(song, queue, index: index);
                      },
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
