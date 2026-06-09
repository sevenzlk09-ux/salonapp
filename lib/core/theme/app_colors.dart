import 'package:flutter/material.dart';

/// AppColors — Elite Cuts Design System
///
/// Dynamic palette support added to handle Light/Dark mode toggling.
abstract final class AppColors {
  /// Global state to control dark/light color values dynamically.
  static bool isDarkMode = false; // defaults to light mode

  // ── Background ─────────────────────────────────────────────────────────────

  /// Splash screen canvas — always pure deep black per DESIGN.md: #0B0B0B
  static Color get splashBackground => const Color(0xFF0B0B0B);

  /// Warm radial glow centre behind logo on splash — #1C1608
  static Color get splashGlowCentre => const Color(0xFF1C1608);

  /// App surface backgrounds
  static Color get backgroundDark => isDarkMode ? const Color(0xFF0B0B0B) : const Color(0xFFFAF9F6);
  static Color get backgroundBase => isDarkMode ? const Color(0xFF0D0D0D) : const Color(0xFFF6F5F2);
  static Color get backgroundWarm => isDarkMode ? const Color(0xFF1A1610) : const Color(0xFFEFECE6);
  static Color get backgroundCard => isDarkMode ? const Color(0xFF141414) : const Color(0xFFFFFFFF);
  static Color get backgroundSheet => isDarkMode ? const Color(0xFF1C1C1C) : const Color(0xFFFFFFFF);

  // ── Gold — Primary Brand ────────────────────────────────────────────────────
  static Color get goldLight => const Color(0xFFD4AF37);
  static Color get goldMid => const Color(0xFFC9A84C);
  static Color get goldDark => const Color(0xFF8B6914);
  static Color get goldMuted => const Color(0xFFA0874A);
  static Color get goldSubtle => isDarkMode ? const Color(0xFF2A2210) : const Color(0xFFFDF8EA);

  // ── Gold Gradient (splash logo ring + wordmark) ─────────────────────────────
  static LinearGradient get goldGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFD4AF37), Color(0xFFC9A84C), Color(0xFF8B6914)],
        stops: [0.0, 0.5, 1.0],
      );

  /// Horizontal variant used for text shimmer effects
  static LinearGradient get goldGradientHorizontal => const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xFF8B6914), Color(0xFFD4AF37), Color(0xFFC9A84C), Color(0xFF8B6914)],
        stops: [0.0, 0.35, 0.65, 1.0],
      );

  /// Radial glow — the warm centre bloom visible on the splash background.
  static RadialGradient get backgroundRadialGlow => const RadialGradient(
        center: Alignment.center,
        radius: 0.75,
        colors: [Color(0xFF1C1608), Color(0xFF0B0B0B)],
        stops: [0.0, 1.0],
      );

  // ── Neutral ─────────────────────────────────────────────────────────────────
  static Color get white => isDarkMode ? const Color(0xFFFFFFFF) : const Color(0xFF141414);
  static Color get white90 => isDarkMode ? const Color(0xE6FFFFFF) : const Color(0xE6141414);
  static Color get white60 => isDarkMode ? const Color(0x99FFFFFF) : const Color(0x99141414);
  static Color get white30 => isDarkMode ? const Color(0x4DFFFFFF) : const Color(0x4D141414);
  static Color get white10 => isDarkMode ? const Color(0x1AFFFFFF) : const Color(0x1A141414);

  // ── Semantic ────────────────────────────────────────────────────────────────
  static Color get success => const Color(0xFF4CAF50);
  static Color get error => const Color(0xFFF44336);
  static Color get warning => const Color(0xFFFF9800);
  static Color get info => const Color(0xFF2196F3);
}
