import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import '../providers/player_provider.dart';
import '../theme/app_colors.dart';

class PlaybackControls extends StatelessWidget {
  final double iconSize;
  final double playButtonSize;

  const PlaybackControls({
    super.key,
    this.iconSize = 28,
    this.playButtonSize = 68,
  });

  @override
  Widget build(BuildContext context) {
    final playerProvider = context.watch<PlayerProvider>();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Shuffle Button
        IconButton(
          icon: Icon(
            Icons.shuffle_rounded,
            color: playerProvider.isShuffle ? AppColors.primaryCyan : AppColors.textMuted,
            size: iconSize,
          ),
          onPressed: () {
            playerProvider.toggleShuffle();
          },
          splashRadius: 24,
        ),

        // Previous Button
        IconButton(
          icon: Icon(
            Icons.skip_previous_rounded,
            color: AppColors.textPrimary,
            size: iconSize + 8,
          ),
          onPressed: () {
            playerProvider.skipToPrevious();
          },
          splashRadius: 28,
        ),

        // Big Play / Pause Button with Gradient
        GestureDetector(
          onTap: () {
            playerProvider.playPause();
          },
          child: Container(
            width: playButtonSize,
            height: playButtonSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryCyan.withValues(alpha: 0.4),
                  blurRadius: 20,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: playerProvider.isBuffering
                  ? const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        color: Colors.black,
                        strokeWidth: 3,
                      ),
                    )
                  : Icon(
                      playerProvider.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: Colors.black,
                      size: playButtonSize * 0.55,
                    ),
            ),
          ),
        ),

        // Next Button
        IconButton(
          icon: Icon(
            Icons.skip_next_rounded,
            color: AppColors.textPrimary,
            size: iconSize + 8,
          ),
          onPressed: () {
            playerProvider.skipToNext();
          },
          splashRadius: 28,
        ),

        // Repeat Button
        IconButton(
          icon: Icon(
            playerProvider.loopMode == LoopMode.one
                ? Icons.repeat_one_rounded
                : Icons.repeat_rounded,
            color: playerProvider.loopMode != LoopMode.off
                ? AppColors.primaryCyan
                : AppColors.textMuted,
            size: iconSize,
          ),
          onPressed: () {
            playerProvider.toggleLoopMode();
          },
          splashRadius: 24,
        ),
      ],
    );
  }
}
