/// AppConstants — Elite Cuts
///
/// Non-visual app-wide constants. Centralised here so they never scatter
/// across the codebase.

library;

abstract final class AppConstants {
  // ── Brand ──────────────────────────────────────────────────────────────────
  static const String appName        = 'Elite Cuts';
  static const String appTagline     = 'Crafting Timeless Style Since 1994';
  static const String appVersion     = '1.0.0';

  // ── Asset paths ────────────────────────────────────────────────────────────
  static const String logoPath       = 'assets/images/logo.png';
  static const String splashBgPath   = 'assets/images/splash_bg.png';

  // ── Layout ─────────────────────────────────────────────────────────────────
  /// Design reference width (Stitch AI canvas)
  static const double designWidth    = 390.0;
  static const double designHeight   = 844.0;

  // ── Animation delays (stagger) ─────────────────────────────────────────────
  static const int staggerBaseMs     = 100;

  // ── Booking constraints ────────────────────────────────────────────────────
  static const int minBookingAdvanceDays = 0;    // same-day allowed
  static const int maxBookingAdvanceDays = 60;   // 2 months out
  static const int slotDurationMinutes   = 30;   // calendar grid unit

  // ── Pagination ─────────────────────────────────────────────────────────────
  static const int pageSize          = 20;
}
