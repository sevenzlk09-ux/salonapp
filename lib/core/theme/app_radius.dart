import 'package:flutter/material.dart';

/// AppRadius — Elite Cuts Design System
///
/// The splash screen has zero rounded corners — the logo uses a perfect circle
/// and the overall screen is rectangular. This signals a design language that
/// prefers:
///   - Circles for avatars and logo marks
///   - Subtle rounding (4–8px) for tags and chips — refined, not bubbly
///   - Moderate rounding (12–16px) for cards and bottom sheets
///   - Sharp or minimal rounding for buttons — luxury brands avoid pill buttons
///
/// This is opposite to playful apps (which use 24px+ everywhere). The restraint
/// in corner radius is intentional and communicates premium quality.

abstract final class AppRadius {
  // ── Radius values ──────────────────────────────────────────────────────────
  static const double none   = 0.0;
  static const double xs     = 2.0;   // hairline chip borders
  static const double sm     = 4.0;   // tags, badges, small chips
  static const double md     = 8.0;   // input fields, small cards
  static const double lg     = 12.0;  // standard cards
  static const double xl     = 16.0;  // large cards, bottom sheet top corners
  static const double xxl    = 24.0;  // modal sheets, overlays
  static const double full   = 999.0; // circles (logo ring, avatars)

  // ── BorderRadius helpers ───────────────────────────────────────────────────
  static const BorderRadius radiusNone = BorderRadius.zero;

  static const BorderRadius radiusXs =
      BorderRadius.all(Radius.circular(xs));

  static const BorderRadius radiusSm =
      BorderRadius.all(Radius.circular(sm));

  static const BorderRadius radiusMd =
      BorderRadius.all(Radius.circular(md));

  static const BorderRadius radiusLg =
      BorderRadius.all(Radius.circular(lg));

  static const BorderRadius radiusXl =
      BorderRadius.all(Radius.circular(xl));

  static const BorderRadius radiusXxl =
      BorderRadius.all(Radius.circular(xxl));

  static const BorderRadius radiusFull =
      BorderRadius.all(Radius.circular(full));

  /// Bottom sheet — only top corners rounded
  static const BorderRadius radiusTopXl = BorderRadius.only(
    topLeft: Radius.circular(xl),
    topRight: Radius.circular(xl),
  );

  static const BorderRadius radiusTopXxl = BorderRadius.only(
    topLeft: Radius.circular(xxl),
    topRight: Radius.circular(xxl),
  );
}
