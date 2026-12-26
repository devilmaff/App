import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../theme/app_colors.dart';

class SongArtworkWidget extends StatelessWidget {
  final int id;
  final ArtworkType type;
  final double size;
  final double borderRadius;
  final Color? glowColor;

  const SongArtworkWidget({
    super.key,
    required this.id,
    this.type = ArtworkType.AUDIO,
    this.size = 50,
    this.borderRadius = 8,
    this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: glowColor != null
            ? [
                BoxShadow(
                  color: glowColor!.withValues(alpha: 0.35),
                  blurRadius: 16,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: QueryArtworkWidget(
          key: ValueKey('${type.name}_$id'),
          id: id,
          type: type,
          artworkWidth: size,
          artworkHeight: size,
          artworkBorder: BorderRadius.circular(borderRadius),
          artworkQuality: FilterQuality.medium,
          artworkFit: BoxFit.cover,
          keepOldArtwork: true,
          nullArtworkWidget: _buildFallback(),
          errorBuilder: (context, error, stackTrace) => _buildFallback(),
        ),
      ),
    );
  }

  Widget _buildFallback() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF162032),
            const Color(0xFF0D1424),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          type == ArtworkType.ARTIST
              ? Icons.person_rounded
              : (type == ArtworkType.ALBUM ? Icons.album_rounded : Icons.music_note_rounded),
          color: AppColors.primaryCyan.withValues(alpha: 0.7),
          size: size * 0.45,
        ),
      ),
    );
  }
}
