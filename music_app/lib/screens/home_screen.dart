import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/song_model.dart';
import '../providers/music_provider.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/album_card.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/song_tile.dart';
import 'album_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onSearchTap;
  final VoidCallback onLibraryTap;

  const HomeScreen({
    super.key,
    required this.onSearchTap,
    required this.onLibraryTap,
  });

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 17) {
      return 'Good afternoon';
    } else {
      return 'Good evening';
    }
  }

  @override
  Widget build(BuildContext context) {
    final musicProvider = context.watch<MusicProvider>();
    final playlistProvider = context.watch<PlaylistProvider>();

    if (musicProvider.isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppColors.primaryCyan),
              SizedBox(height: 16),
              Text(
                'Scanning local music...',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    if (!musicProvider.hasPermission) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: EmptyStateWidget(
          icon: Icons.folder_open_rounded,
          title: 'Permission Required',
          message:
              'VibeTune plays music stored on your device. Please grant storage access to scan your local audio files.',
          buttonText: 'Grant Permission',
          onButtonPressed: () {
            musicProvider.requestPermission();
          },
        ),
      );
    }

    final songs = musicProvider.songs;
    if (songs.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: EmptyStateWidget(
          icon: Icons.music_off_rounded,
          title: 'No Audio Files Found',
          message:
              'No supported music files (MP3, M4A, FLAC, WAV, AAC) were found on your device storage.',
          buttonText: 'Rescan Storage',
          onButtonPressed: () {
            musicProvider.rescanLibrary();
          },
        ),
      );
    }

    final recentlyPlayed = playlistProvider.getRecentlyPlayedSongs(musicProvider, limit: 8);
    final favoriteSongs = playlistProvider.getFavoriteSongs(musicProvider);
    final recentlyAdded = musicProvider.getRecentlyAdded(limit: 6);
    final albums = musicProvider.albums;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryCyan,
          backgroundColor: AppColors.surfaceLight,
          onRefresh: () async {
            await musicProvider.rescanLibrary();
          },
          child: CustomScrollView(
            slivers: [
              // Header with Logo, Greeting & Search Action
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              'assets/logo/vibetune_icon.png',
                              width: 38,
                              height: 38,
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, err, st) => Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.music_note_rounded, color: Colors.black, size: 22),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getGreeting(),
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Text(
                                'VibeTune',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.search_rounded, size: 28),
                        color: AppColors.textPrimary,
                        onPressed: onSearchTap,
                      ),
                    ],
                  ),
                ),
              ),

              // Shuffle All Quick Play Banner
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0F2B38), Color(0xFF131D30)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primaryCyan.withValues(alpha: 0.25),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Quick Shuffle',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${songs.length} tracks available offline',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryCyan.withValues(alpha: 0.4),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.shuffle_rounded, color: Colors.black, size: 26),
                            onPressed: () {
                              context.read<PlayerProvider>().playAll(songs, shuffle: true);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Recently Played Section (if any history)
              if (recentlyPlayed.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _buildSectionHeader(
                    title: 'Recently Played',
                    trailingText: 'See all',
                    onTrailingTap: onLibraryTap,
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: recentlyPlayed.length,
                      itemBuilder: (context, index) {
                        final song = recentlyPlayed[index];
                        return _buildMiniSongCard(context, song, recentlyPlayed, index, context.read<PlayerProvider>());
                      },
                    ),
                  ),
                ),
              ],

              // Favorite Tracks Section (if any favorited)
              if (favoriteSongs.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _buildSectionHeader(
                    title: 'Favorite Tracks',
                    trailingText: '${favoriteSongs.length} songs',
                    onTrailingTap: onLibraryTap,
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final song = favoriteSongs[index];
                      return SongTile(song: song, queue: favoriteSongs, index: index);
                    },
                    childCount: favoriteSongs.take(4).length,
                  ),
                ),
              ],

              // Featured Albums Carousel (if albums exist)
              if (albums.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _buildSectionHeader(
                    title: 'Albums',
                    trailingText: '${albums.length} albums',
                    onTrailingTap: onLibraryTap,
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 200,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: albums.length,
                      itemBuilder: (context, index) {
                        final album = albums[index];
                        return AlbumCard(
                          album: album,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AlbumDetailScreen(album: album),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],

              // Recently Added Section
              if (recentlyAdded.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _buildSectionHeader(
                    title: 'Recently Added',
                    trailingText: 'All Songs',
                    onTrailingTap: onLibraryTap,
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final song = recentlyAdded[index];
                      return SongTile(song: song, queue: recentlyAdded, index: index);
                    },
                    childCount: recentlyAdded.length,
                  ),
                ),
              ],

              // All Songs Section Preview
              SliverToBoxAdapter(
                child: _buildSectionHeader(
                  title: 'All Local Songs',
                  trailingText: '${songs.length} tracks',
                  onTrailingTap: onLibraryTap,
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final song = songs[index];
                    return SongTile(song: song, queue: songs, index: index);
                  },
                  childCount: songs.take(15).length,
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    String? trailingText,
    VoidCallback? onTrailingTap,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          if (trailingText != null)
            GestureDetector(
              onTap: onTrailingTap,
              child: Text(
                trailingText,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryCyan,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMiniSongCard(
    BuildContext context,
    Song song,
    List<Song> queue,
    int index,
    PlayerProvider playerProvider,
  ) {
    return GestureDetector(
      onTap: () {
        playerProvider.playSong(song, queue, index: index);
      },
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppColors.card,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/default_album_art.png',
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, st) => const Icon(Icons.music_note, color: AppColors.primaryCyan),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              song.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
            Text(
              song.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
