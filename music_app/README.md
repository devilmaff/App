# 🎵 VibeTune — Offline Music Player

[![Flutter](https://img.shields.io/badge/Flutter-3.35.6-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.9.2-0175C2?logo=dart)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android)](https://www.android.com)
[![Offline](https://img.shields.io/badge/Network-100%25%20Offline-green)]()

**VibeTune** is a production-quality, offline MP3 music player for Android crafted with Flutter & Dart. Featuring a Spotify-inspired dark aesthetic, vibrant neon cyan and electric emerald accents, and an offline-first architecture. It plays audio files stored locally on device storage without requiring an internet connection.

---

## ✨ Features

- **🚀 100% Offline-First Architecture**: No cloud APIs, no streaming dependencies, zero tracking, works fully in Airplane mode.
- **🎧 Local Media Scanning**: Automatically indexes MP3, M4A, FLAC, WAV, AAC, and OGG files from Android MediaStore.
- **🖼️ Embedded Album Artwork**: High-performance artwork extraction with stylish procedural fallbacks.
- **🔊 True Android Background Playback**:
  - Uninterrupted audio when minimizing the app, locking the screen, or switching apps.
  - Native Android media notification with cover art, playback controls, and seekbar.
  - MediaSession & lock-screen controls.
  - Audio focus management (ducks/pauses during phone calls and interruptions).
  - Headphone disconnect auto-pause.
- **🎼 Full-Screen Immersive Player**:
  - Glowing ambient album artwork.
  - Responsive scrub bar with real-time seeking.
  - Shuffle, loop modes (Off, All, One), and playback speed (0.5x – 2.0x).
  - Sleep timer countdown with auto-stop.
  - Volume slider and track queue bottom sheet.
- **📱 Docked Mini-Player**:
  - Spotify-style persistent mini-player docked above navigation tabs.
  - Swipe left/right gestures to skip songs, tap to open the full player.
- **📂 Library & Organization**:
  - Tabs: Songs, Albums, Artists, Playlists, and Favorites.
  - Multi-criteria sorting: Title (A-Z / Z-A), Artist (A-Z), Recently Added, and Duration.
- **💾 Local SQLite Database**:
  - Custom user playlists (Create, Rename, Delete, Reorder, Add/Remove tracks).
  - Favorite tracks with instant heart toggle.
  - Listening history with play counts and recently played songs.
- **🎨 Theme & Accent Customization**:
  - Customizable accent palettes: *Vibe Cyan & Emerald*, *Electric Green*, *Cyber Violet*, *Sunset Amber*, and *Neon Rose*.
  - Ringtones/short audio filter (<15s) toggle.

---

## 🏗️ Architecture & Project Structure

```
lib/
├── main.dart                      # App entry point + JustAudioBackground setup
├── app.dart                       # MultiProvider DI + Material app configuration
├── models/
│   ├── song_model.dart            # Local track model + MediaItem & AudioSource mapper
│   ├── album_model.dart           # Album entity
│   ├── artist_model.dart          # Artist entity
│   └── playlist_model.dart        # User playlist model
├── services/
│   ├── audio_player_service.dart  # JustAudio + AudioSession background manager
│   ├── music_scanner_service.dart # on_audio_query MediaStore discovery
│   ├── database_service.dart      # Local SQLite database (Favorites, History, Playlists)
│   └── preferences_service.dart   # SharedPreferences persistence (Themes, Filters)
├── providers/
│   ├── music_provider.dart        # Music library state & search
│   ├── player_provider.dart       # Playback states, queue, and playback controls
│   ├── playlist_provider.dart     # Playlists, favorites, and history state
│   └── settings_provider.dart     # Accent theme & sleep timer
├── screens/
│   ├── main_screen.dart           # Root shell with docked MiniPlayer and navigation bar
│   ├── home_screen.dart           # Greeting, quick shuffle, recently played, favorites
│   ├── library_screen.dart        # 5 tabbed library (Songs, Albums, Artists, Playlists, Favs)
│   ├── search_screen.dart         # Instant search across songs, artists, and albums
│   ├── player_screen.dart         # Full-screen immersive player
│   ├── playlist_detail_screen.dart# Playlist track manager
│   ├── album_detail_screen.dart   # Album view
│   ├── artist_detail_screen.dart  # Artist view
│   └── settings_screen.dart       # Theme accents, scanner controls, privacy notice
├── widgets/
│   ├── mini_player.dart           # Persistent docked player with gestures
│   ├── song_tile.dart             # Song list tile with playback indicator & options sheet
│   ├── song_artwork_widget.dart   # Album art with caching and fallback gradient
│   ├── playback_controls.dart     # Shuffle, Prev, Play/Pause, Next, Repeat
│   ├── queue_bottom_sheet.dart    # Reorderable queue sheet
│   ├── add_to_playlist_dialog.dart# Playlist selector modal
│   ├── empty_state_widget.dart    # Styled empty state with action buttons
│   ├── album_card.dart            # Album card
│   └── playlist_card.dart         # Playlist card
└── theme/
    ├── app_colors.dart            # Obsidian black, neon cyan & electric emerald tokens
    └── app_theme.dart             # ThemeData with custom slider & card styling
```

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (3.35+ recommended)
- Java 17 LTS
- Android SDK (API 34+)

### 1. Configure Flutter JDK
```bash
flutter config --jdk-dir="C:\Program Files\Microsoft\jdk-17.0.20.101-hotspot"
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Verify Code Quality
```bash
flutter analyze
```

---

## 📱 Running the Application

### Launch Android Emulator
```bash
flutter emulators --launch Medium_Phone_API_36.1
```

### Run on Connected Device / Emulator
```bash
flutter run
```

---

## 📦 Building the APK

### Build Debug APK:
```bash
flutter build apk --debug
```

### Build Release APK:
```bash
flutter build apk --release
```
The output APK will be generated at:
`build/app/outputs/flutter-apk/app-release.apk`

---

## 🔒 Background Audio & Permissions

The app declares the following in `android/app/src/main/AndroidManifest.xml`:
- `WAKE_LOCK`: Keeps audio thread alive during playback.
- `FOREGROUND_SERVICE` & `FOREGROUND_SERVICE_MEDIA_PLAYBACK`: Required for Android 14+ background audio service.
- `READ_MEDIA_AUDIO`: For Android 13+ audio file access.
- `READ_EXTERNAL_STORAGE`: For Android 12 and below.
- `com.ryanheise.audioservice.AudioService`: Background media service.
- `com.ryanheise.audioservice.MediaButtonReceiver`: Headset and Bluetooth media controls.

### How to Test Background Playback:
1. Start playing any song in VibeTune.
2. Minimize the app by pressing the Home button or opening another app.
3. Observe that audio continues playing seamlessly.
4. Pull down the Android notification shade to see the media notification with artwork and playback controls.
5. Lock the device screen: verify that playback continues and lock-screen controls work.
6. Unplug headphones: verify playback pauses automatically.
