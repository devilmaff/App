import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../theme/app_colors.dart';
import '../utils/audio_sort_type.dart';
import '../widgets/album_card.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/playlist_card.dart';
import '../widgets/song_artwork_widget.dart';
import '../widgets/song_tile.dart';
import 'album_detail_screen.dart';
import 'artist_detail_screen.dart';
import 'playlist_detail_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final musicProvider = context.watch<MusicProvider>();
    final playlistProvider = context.watch<PlaylistProvider>();
    final playerProvider = context.watch<PlayerProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Your Library'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Rescan Library',
            onPressed: () {
              musicProvider.rescanLibrary();
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: AppColors.primaryCyan,
          labelColor: AppColors.primaryCyan,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          indicatorWeight: 3,
          tabs: [
            Tab(text: 'Songs (${musicProvider.songs.length})'),
            Tab(text: 'Albums (${musicProvider.albums.length})'),
            Tab(text: 'Artists (${musicProvider.artists.length})'),
            Tab(text: 'Playlists (${playlistProvider.playlists.length})'),
            Tab(text: 'Favorites (${playlistProvider.favoriteIds.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSongsTab(context, musicProvider, playerProvider),
          _buildAlbumsTab(context, musicProvider),
          _buildArtistsTab(context, musicProvider),
          _buildPlaylistsTab(context, playlistProvider),
          _buildFavoritesTab(context, musicProvider, playlistProvider, playerProvider),
        ],
      ),
    );
  }

  // ==================== 1. SONGS TAB ====================
  Widget _buildSongsTab(
    BuildContext context,
    MusicProvider musicProvider,
    PlayerProvider playerProvider,
  ) {
    final songs = musicProvider.songs;

    if (songs.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.music_note_rounded,
        title: 'No Songs Found',
        message: 'No supported audio files found on your storage.',
      );
    }

    return Column(
      children: [
        // Sort & Play All Toolbar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${songs.length} tracks',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              Row(
                children: [
                  PopupMenuButton<AudioSortType>(
                    icon: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.sort_rounded, size: 18, color: AppColors.primaryCyan),
                        SizedBox(width: 4),
                        Text('Sort', style: TextStyle(color: AppColors.primaryCyan, fontSize: 13, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    color: AppColors.surface,
                    onSelected: (sort) {
                      musicProvider.setSortType(sort);
                    },
                    itemBuilder: (context) => AudioSortType.values.map((sort) {
                      final isSelected = musicProvider.sortType == sort;
                      return PopupMenuItem<AudioSortType>(
                        value: sort,
                        child: Row(
                          children: [
                            if (isSelected)
                              const Icon(Icons.check_rounded, color: AppColors.primaryCyan, size: 18)
                            else
                              const SizedBox(width: 18),
                            const SizedBox(width: 8),
                            Text(sort.displayName),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.shuffle_rounded, color: AppColors.primaryCyan),
                    onPressed: () {
                      playerProvider.playAll(songs, shuffle: true);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 120),
            itemCount: songs.length,
            itemBuilder: (context, index) {
              final song = songs[index];
              return SongTile(song: song, queue: songs, index: index);
            },
          ),
        ),
      ],
    );
  }

  // ==================== 2. ALBUMS TAB ====================
  Widget _buildAlbumsTab(BuildContext context, MusicProvider musicProvider) {
    final albums = musicProvider.albums;

    if (albums.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.album_rounded,
        title: 'No Albums Found',
        message: 'No music albums detected in storage.',
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.76,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: albums.length,
      itemBuilder: (context, index) {
        final album = albums[index];
        return AlbumCard(
          album: album,
          size: double.infinity,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AlbumDetailScreen(album: album)),
            );
          },
        );
      },
    );
  }

  // ==================== 3. ARTISTS TAB ====================
  Widget _buildArtistsTab(BuildContext context, MusicProvider musicProvider) {
    final artists = musicProvider.artists;

    if (artists.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.person_rounded,
        title: 'No Artists Found',
        message: 'No artists found in device audio metadata.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
      itemCount: artists.length,
      itemBuilder: (context, index) {
        final artist = artists[index];
        return ListTile(
          leading: SongArtworkWidget(
            id: artist.id,
            type: ArtworkType.ARTIST,
            size: 50,
            borderRadius: 25,
          ),
          title: Text(
            artist.artist,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          subtitle: Text(
            '${artist.numberOfTracks ?? 0} tracks',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ArtistDetailScreen(artist: artist)),
            );
          },
        );
      },
    );
  }

  // ==================== 4. PLAYLISTS TAB ====================
  Widget _buildPlaylistsTab(BuildContext context, PlaylistProvider playlistProvider) {
    final playlists = playlistProvider.playlists;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 70),
        child: FloatingActionButton.extended(
          backgroundColor: AppColors.primaryCyan,
          foregroundColor: Colors.black,
          icon: const Icon(Icons.add_rounded),
          label: const Text('New Playlist', style: TextStyle(fontWeight: FontWeight.bold)),
          onPressed: () => _showCreatePlaylistDialog(context, playlistProvider),
        ),
      ),
      body: playlists.isEmpty
          ? EmptyStateWidget(
              icon: Icons.queue_music_rounded,
              title: 'No Playlists Created',
              message: 'Create your first custom playlist to organize your local tracks.',
              buttonText: 'Create Playlist',
              onButtonPressed: () => _showCreatePlaylistDialog(context, playlistProvider),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 140),
              itemCount: playlists.length,
              separatorBuilder: (ctx, i) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final playlist = playlists[index];
                return PlaylistCard(
                  playlist: playlist,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlaylistDetailScreen(playlist: playlist),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  // ==================== 5. FAVORITES TAB ====================
  Widget _buildFavoritesTab(
    BuildContext context,
    MusicProvider musicProvider,
    PlaylistProvider playlistProvider,
    PlayerProvider playerProvider,
  ) {
    final favorites = playlistProvider.getFavoriteSongs(musicProvider);

    if (favorites.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.favorite_border_rounded,
        title: 'No Favorites Yet',
        message: 'Tap the heart icon on any song to add it to your favorites.',
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${favorites.length} favorited songs',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.favoriteRed,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                icon: const Icon(Icons.shuffle_rounded, size: 18),
                label: const Text('Shuffle Favorites', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                onPressed: () {
                  playerProvider.playAll(favorites, shuffle: true);
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 120),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final song = favorites[index];
              return SongTile(song: song, queue: favorites, index: index);
            },
          ),
        ),
      ],
    );
  }

  void _showCreatePlaylistDialog(BuildContext context, PlaylistProvider playlistProvider) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create New Playlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter playlist title',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                await playlistProvider.createPlaylist(name);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
