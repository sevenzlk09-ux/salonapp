import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// AppTypography — Elite Cuts Design System
///
/// Two fonts extracted from the splash screen:
///
/// DISPLAY — Playfair Display (serif)
///   "ELITE CUTS" is set in a wide-tracked, high-contrast serif. Playfair Display
///   is the closest Google Font match: thick/thin stroke contrast, elegant serifs,
///   luxury editorial feel. Used for all headings, section titles, brand wordmarks.
///
/// BODY — Jost (geometric sans-serif)
///   "CRAFTING TIMELESS STYLE SINCE 1994" is a tight, small-caps, wide-tracked
///   sans-serif. Jost is geometric, clean, and pairs beautifully with Playfair.
///   Used for body copy, labels, captions, navigation items.
///
/// LETTER SPACING
///   The splash shows aggressive tracking on both text elements — a hallmark
///   of luxury brand typography. We encode this as named spacing constants.

abstract final class AppTypography {
  // ── Letter spacing tokens (extracted from splash) ──────────────────────────
  static const double _trackingDisplay = 6.0;   // "ELITE CUTS" — very wide
  static const double _trackingSubtitle = 3.0;  // "CRAFTING TIMELESS..." — wide
  static const double _trackingLabel = 1.5;     // UI labels — moderate
  static const double _trackingBody = 0.3;      // body copy — minimal

  // ── Display / Headings (Playfair Display) ──────────────────────────────────

  /// Splash wordmark — "ELITE CUTS"
  static TextStyle get displayLarge => GoogleFonts.playfairDisplay(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: _trackingDisplay,
        color: AppColors.goldLight,
        height: 1.1,
      );

  /// Section hero titles
  static TextStyle get displayMedium => GoogleFonts.playfairDisplay(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        letterSpacing: _trackingDisplay * 0.6,
        color: AppColors.white,
        height: 1.2,
      );

  /// Card headings, modal titles
  static TextStyle get displaySmall => GoogleFonts.playfairDisplay(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
        color: AppColors.white,
        height: 1.3,
      );

  // ── Headings (Playfair Display) ─────────────────────────────────────────────

  static TextStyle get headlineLarge => GoogleFonts.playfairDisplay(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.0,
        color: AppColors.white,
        height: 1.3,
      );

  static TextStyle get headlineMedium => GoogleFonts.playfairDisplay(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.8,
        color: AppColors.white,
        height: 1.4,
      );

  // ── Subtitle / Tagline (Jost) ───────────────────────────────────────────────

  /// Splash tagline — "CRAFTING TIMELESS STYLE SINCE 1994"
  static TextStyle get tagline => GoogleFonts.jost(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        letterSpacing: _trackingSubtitle,
        color: AppColors.white60,
        height: 1.4,
      );

  /// Section subtitles
  static TextStyle get titleLarge => GoogleFonts.jost(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        letterSpacing: _trackingLabel,
        color: AppColors.white90,
        height: 1.4,
      );

  static TextStyle get titleMedium => GoogleFonts.jost(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        letterSpacing: _trackingLabel,
        color: AppColors.white90,
        height: 1.4,
      );

  // ── Body (Jost) ─────────────────────────────────────────────────────────────

  static TextStyle get bodyLarge => GoogleFonts.jost(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        letterSpacing: _trackingBody,
        color: AppColors.white90,
        height: 1.6,
      );

  static TextStyle get bodyMedium => GoogleFonts.jost(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        letterSpacing: _trackingBody,
        color: AppColors.white60,
        height: 1.6,
      );

  static TextStyle get bodySmall => GoogleFonts.jost(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        letterSpacing: _trackingBody,
        color: AppColors.white60,
        height: 1.5,
      );

  // ── Labels / Navigation (Jost) ──────────────────────────────────────────────

  static TextStyle get labelLarge => GoogleFonts.jost(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: _trackingLabel,
        color: AppColors.white,
        height: 1.0,
      );

  static TextStyle get labelMedium => GoogleFonts.jost(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: _trackingLabel,
        color: AppColors.white60,
        height: 1.0,
      );

  static TextStyle get labelSmall => GoogleFonts.jost(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.0,
        color: AppColors.white30,
        height: 1.0,
      );

  // ── Button (Jost) ────────────────────────────────────────────────────────────

  static TextStyle get buttonLarge => GoogleFonts.jost(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: _trackingLabel,
        color: AppColors.backgroundDark,
        height: 1.0,
      );

  static TextStyle get buttonMedium => GoogleFonts.jost(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: _trackingLabel,
        color: AppColors.backgroundDark,
        height: 1.0,
      );

  // ── Price (Playfair Display — numbers look elegant in serif) ─────────────────

  static TextStyle get priceLarge => GoogleFonts.playfairDisplay(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
        color: AppColors.goldLight,
        height: 1.0,
      );

  static TextStyle get priceMedium => GoogleFonts.playfairDisplay(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        color: AppColors.goldLight,
        height: 1.0,
      );
}
