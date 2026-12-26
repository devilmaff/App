import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:provider/provider.dart';
import '../models/album_model.dart';
import '../models/artist_model.dart';
import '../models/song_model.dart';
import '../providers/music_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/album_card.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/song_artwork_widget.dart';
import '../widgets/song_tile.dart';
import 'album_detail_screen.dart';
import 'artist_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final musicProvider = context.watch<MusicProvider>();
    final searchResults = musicProvider.search(_query);

    final List<Song> matchedSongs = searchResults['songs'] ?? [];
    final List<Album> matchedAlbums = searchResults['albums'] ?? [];
    final List<Artist> matchedArtists = searchResults['artists'] ?? [];

    final hasResults = matchedSongs.isNotEmpty || matchedAlbums.isNotEmpty || matchedArtists.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Search'),
      ),
      body: Column(
        children: [
          // Search Input Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.cardBorder,
                  width: 1,
                ),
              ),
              child: TextField(
                controller: _searchController,
                autofocus: false,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Search songs, artists, albums...',
                  hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 15),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primaryCyan),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _query = '';
                            });
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onChanged: (val) {
                  setState(() {
                    _query = val;
                  });
                },
              ),
            ),
          ),

          // Search Results or Empty State
          Expanded(
            child: _query.trim().isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.search_rounded,
                    title: 'Search Local Music',
                    message: 'Type a song title, artist, or album name to find your tracks instantly.',
                  )
                : !hasResults
                    ? EmptyStateWidget(
                        icon: Icons.search_off_rounded,
                        title: 'No Matches Found',
                        message: 'No local music found matching "$_query".',
                      )
                    : ListView(
                        padding: const EdgeInsets.only(bottom: 120),
                        children: [
                          // Matching Artists
                          if (matchedArtists.isNotEmpty) ...[
                            _buildCategoryHeader('Artists (${matchedArtists.length})'),
                            SizedBox(
                              height: 110,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                itemCount: matchedArtists.length,
                                itemBuilder: (context, index) {
                                  final artist = matchedArtists[index];
                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => ArtistDetailScreen(artist: artist),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: 80,
                                      margin: const EdgeInsets.only(right: 14),
                                      child: Column(
                                        children: [
                                          SongArtworkWidget(
                                            id: artist.id,
                                            type: ArtworkType.ARTIST,
                                            size: 60,
                                            borderRadius: 30,
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            artist.artist,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],

                          // Matching Albums
                          if (matchedAlbums.isNotEmpty) ...[
                            _buildCategoryHeader('Albums (${matchedAlbums.length})'),
                            SizedBox(
                              height: 180,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                itemCount: matchedAlbums.length,
                                itemBuilder: (context, index) {
                                  final album = matchedAlbums[index];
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
                          ],

                          // Matching Songs
                          if (matchedSongs.isNotEmpty) ...[
                            _buildCategoryHeader('Songs (${matchedSongs.length})'),
                            ...matchedSongs.map(
                              (song) => SongTile(
                                song: song,
                                queue: matchedSongs,
                              ),
                            ),
                          ],
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryCyan,
        ),
      ),
    );
  }
}
