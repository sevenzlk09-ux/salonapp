import 'package:flutter/material.dart';

/// AppColors — Elite Cuts Design System
///
/// Source of truth: DESIGN.md (Stitch AI export).
///
/// BACKGROUND
///   [splashBackground]  #0B0B0B — pure deep black used as the splash canvas.
///                        Source: DESIGN.md "Pure Deep Black (#0B0B0B)".
///                        Previously [backgroundDark] was incorrectly set to
///                        #080808 — corrected to match DESIGN.md exactly.
///   [splashGlowCentre]  #1C1608 — the warm radial glow tint at the centre of
///                        the splash background, behind the logo.
///   [backgroundBase]    #0D0D0D — base surface for non-splash screens.
///   [backgroundWarm]    #1A1610 — warm inner fill of the logo circle.
///   [backgroundCard]    #141414 — card surfaces. Source: DESIGN.md surface tiers.
///   [backgroundSheet]   #1C1C1C — elevated sheet surfaces.
///
/// GOLD — Primary brand colour
///   [goldLight]   #D4AF37 — primary CTA, active states. Source: DESIGN.md primary.
///   [goldMid]     #C9A84C — logo ring border, mid-gradient.
///   [goldDark]    #8B6914 — pressed/disabled gold states.
///   [goldMuted]   #A0874A — decorative tick marks, borders.
///   [goldSubtle]  #2A2210 — dark gold surface tint, overlays.
///
/// NEUTRAL
///   [white]       #FFFFFF — primary text on dark surfaces.
///   [white90]     90% opacity white — secondary text.
///   [white60]     60% opacity white — hint/placeholder text.
///   [white30]     30% opacity white — disabled/inactive.
///   [white10]     10% opacity white — dividers, hairlines.
///
/// SEMANTIC
///   [success]  #4CAF50 — booking confirmed.
///   [error]    #F44336 — errors/cancellations.
///   [warning]  #FF9800 — pending/waitlist.
///   [info]     #2196F3 — informational toasts.

abstract final class AppColors {
  // ── Background ─────────────────────────────────────────────────────────────

  /// Splash screen canvas — DESIGN.md source of truth: #0B0B0B
  static const Color splashBackground = Color(0xFF0B0B0B);

  /// Warm radial glow centre behind logo on splash — #1C1608
  static const Color splashGlowCentre = Color(0xFF1C1608);

  /// App surface backgrounds (non-splash screens)
  static const Color backgroundDark = Color(0xFF0B0B0B);
  static const Color backgroundBase = Color(0xFF0D0D0D);
  static const Color backgroundWarm = Color(0xFF1A1610);
  static const Color backgroundCard = Color(0xFF141414);
  static const Color backgroundSheet = Color(0xFF1C1C1C);

  // ── Gold — Primary Brand ────────────────────────────────────────────────────
  static const Color goldLight = Color(0xFFD4AF37);
  static const Color goldMid = Color(0xFFC9A84C);
  static const Color goldDark = Color(0xFF8B6914);
  static const Color goldMuted = Color(0xFFA0874A);
  static const Color goldSubtle = Color(0xFF2A2210);

  // ── Gold Gradient (splash logo ring + wordmark) ─────────────────────────────
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldLight, goldMid, goldDark],
    stops: [0.0, 0.5, 1.0],
  );

  /// Horizontal variant used for text shimmer effects
  static const LinearGradient goldGradientHorizontal = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [goldDark, goldLight, goldMid, goldDark],
    stops: [0.0, 0.35, 0.65, 1.0],
  );

  /// Radial glow — the warm centre bloom visible on the splash background.
  /// Uses [splashGlowCentre] → [splashBackground] to match DESIGN.md exactly.
  static const RadialGradient backgroundRadialGlow = RadialGradient(
    center: Alignment.center,
    radius: 0.75,
    colors: [splashGlowCentre, splashBackground],
    stops: [0.0, 1.0],
  );

  // ── Neutral ─────────────────────────────────────────────────────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color white90 = Color(0xE6FFFFFF);
  static const Color white60 = Color(0x99FFFFFF);
  static const Color white30 = Color(0x4DFFFFFF);
  static const Color white10 = Color(0x1AFFFFFF);

  // ── Semantic ────────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFF44336);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);
}
