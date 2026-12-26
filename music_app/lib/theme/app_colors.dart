import 'package:flutter/material.dart';

class AppColors {
  // Core dark background colors
  static const Color background = Color(0xFF090D16);
  static const Color surface = Color(0xFF101726);
  static const Color surfaceLight = Color(0xFF172238);
  static const Color card = Color(0xFF131D30);
  static const Color cardBorder = Color(0xFF1E2D4A);

  // Accent Colors (Electric Cyan & Neon Emerald)
  static const Color primaryCyan = Color(0xFF00E5FF);
  static const Color primaryEmerald = Color(0xFF10E599);
  static const Color accentNeon = Color(0xFF00F5A0);
  static const Color accentSecondary = Color(0xFF38EF7D);

  // Text Colors
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  // Interactive / Functional
  static const Color favoriteRed = Color(0xFFFF3366);
  static const Color warningOrange = Color(0xFFFF9800);
  static const Color successGreen = Color(0xFF10E599);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryCyan, primaryEmerald],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF131E33), Color(0xFF0F1728)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkFadeGradient = LinearGradient(
    colors: [Colors.transparent, Color(0xFF090D16)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

enum AccentTheme {
  cyanEmerald,
  spotifyGreen,
  cyberViolet,
  sunsetAmber,
  neonRose,
}

extension AccentThemeExtension on AccentTheme {
  String get displayName {
    switch (this) {
      case AccentTheme.cyanEmerald:
        return 'Vibe Cyan & Emerald';
      case AccentTheme.spotifyGreen:
        return 'Electric Green';
      case AccentTheme.cyberViolet:
        return 'Cyber Violet';
      case AccentTheme.sunsetAmber:
        return 'Sunset Amber';
      case AccentTheme.neonRose:
        return 'Neon Rose';
    }
  }

  Color get primaryColor {
    switch (this) {
      case AccentTheme.cyanEmerald:
        return const Color(0xFF00E5FF);
      case AccentTheme.spotifyGreen:
        return const Color(0xFF1DB954);
      case AccentTheme.cyberViolet:
        return const Color(0xFFA855F7);
      case AccentTheme.sunsetAmber:
        return const Color(0xFFFF9100);
      case AccentTheme.neonRose:
        return const Color(0xFFFF2E93);
    }
  }

  Color get secondaryColor {
    switch (this) {
      case AccentTheme.cyanEmerald:
        return const Color(0xFF10E599);
      case AccentTheme.spotifyGreen:
        return const Color(0xFF10E599);
      case AccentTheme.cyberViolet:
        return const Color(0xFF6366F1);
      case AccentTheme.sunsetAmber:
        return const Color(0xFFFF3D00);
      case AccentTheme.neonRose:
        return const Color(0xFFFF8A00);
    }
  }

  LinearGradient get gradient {
    return LinearGradient(
      colors: [primaryColor, secondaryColor],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }
}
