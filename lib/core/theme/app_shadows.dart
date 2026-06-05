import 'package:flutter/material.dart';
import 'app_colors.dart';

/// AppShadows — Elite Cuts Design System
///
/// The splash screen uses light (luminosity) rather than shadows to create depth.
/// The radial glow behind the logo lifts it from the background through brightness,
/// not through drop shadows. This informs our elevation system:
///
///   - Avoid hard Material-style grey shadows on dark surfaces
///   - Use GOLD glow shadows for interactive/elevated gold elements (CTAs, logo)
///   - Use subtle BLACK depth shadows for cards and sheets
///   - The warm radial glow is encoded as a special background effect
///
/// Elevation levels map to shadow intensity, not colour change (unlike light themes).

abstract final class AppShadows {
  // ── Black depth shadows (cards, sheets) ────────────────────────────────────

  /// Level 1 — barely lifted (list items, inactive cards)
  static const List<BoxShadow> elevation1 = [
    BoxShadow(
      color: Color(0x33000000),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  /// Level 2 — standard card elevation
  static const List<BoxShadow> elevation2 = [
    BoxShadow(
      color: Color(0x4D000000),
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
  ];

  /// Level 3 — bottom sheets, modals
  static const List<BoxShadow> elevation3 = [
    BoxShadow(
      color: Color(0x66000000),
      blurRadius: 16,
      offset: Offset(0, 8),
    ),
  ];

  /// Level 4 — overlays, drawers
  static const List<BoxShadow> elevation4 = [
    BoxShadow(
      color: Color(0x80000000),
      blurRadius: 24,
      offset: Offset(0, 12),
    ),
  ];

  // ── Gold glow shadows (logo ring, CTA buttons, active states) ──────────────
  /// Subtle gold halo — hover states, selected service cards
  static final List<BoxShadow> goldGlowSm = [
    BoxShadow(
      color: AppColors.goldLight.withValues(alpha: 0.25),
      blurRadius: 12,
      spreadRadius: 0,
      offset: Offset.zero,
    ),
  ];

  /// Medium gold glow — primary buttons, active tab indicators
  static final List<BoxShadow> goldGlowMd = [
    BoxShadow(
      color: AppColors.goldLight.withValues(alpha: 0.35),
      blurRadius: 20,
      spreadRadius: 2,
      offset: Offset.zero,
    ),
  ];

  /// Large gold glow — splash logo ring, hero elements
  /// Maps directly to the luminous halo visible around the "E" logo on splash
  static final List<BoxShadow> goldGlowLg = [
    BoxShadow(
      color: AppColors.goldLight.withValues(alpha: 0.20),
      blurRadius: 40,
      spreadRadius: 8,
      offset: Offset.zero,
    ),
    BoxShadow(
      color: AppColors.goldMid.withValues(alpha: 0.15),
      blurRadius: 80,
      spreadRadius: 16,
      offset: Offset.zero,
    ),
  ];

  // ── Inset shadows (pressed states, input fields) ───────────────────────────
  static const List<BoxShadow> inset1 = [
    BoxShadow(
      color: Color(0x33000000),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];
}
