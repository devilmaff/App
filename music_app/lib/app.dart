import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/music_provider.dart';
import 'providers/player_provider.dart';
import 'providers/playlist_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/main_screen.dart';
import 'theme/app_theme.dart';

class VibeTuneApp extends StatelessWidget {
  const VibeTuneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => MusicProvider()),
        ChangeNotifierProvider(create: (_) => PlaylistProvider()),
        ChangeNotifierProxyProvider<PlaylistProvider, PlayerProvider>(
          create: (_) => PlayerProvider(),
          update: (_, playlistProvider, playerProvider) {
            final player = playerProvider ?? PlayerProvider();
            player.updatePlaylistProvider(playlistProvider);
            return player;
          },
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: 'VibeTune',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.getTheme(accentTheme: settings.accentTheme),
            home: const MainScreen(),
          );
        },
      ),
    );
  }
}
