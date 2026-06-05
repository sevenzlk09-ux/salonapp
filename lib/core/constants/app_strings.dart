/// AppStrings — Elite Cuts
///
/// All user-facing strings in one place. Makes future localisation trivial —
/// swap this file for an ARB/intl implementation without touching any widget.

library;

abstract final class AppStrings {
  // ── Splash ─────────────────────────────────────────────────────────────────
  static const String splashTagline  = 'CRAFTING TIMELESS STYLE SINCE 1994';
  static const String brandName      = 'ELITE CUTS';

  // ── Navigation ─────────────────────────────────────────────────────────────
  static const String navHome        = 'Home';
  static const String navServices    = 'Services';
  static const String navBookings    = 'Bookings';
  static const String navProfile     = 'Profile';

  // ── Common actions ─────────────────────────────────────────────────────────
  static const String actionBook     = 'Book Now';
  static const String actionConfirm  = 'Confirm';
  static const String actionCancel   = 'Cancel';
  static const String actionBack     = 'Back';
  static const String actionSeeAll   = 'See All';
  static const String actionContinue = 'Continue';

  // ── States ─────────────────────────────────────────────────────────────────
  static const String loading        = 'Loading...';
  static const String errorGeneric   = 'Something went wrong. Please try again.';
  static const String noInternet     = 'No internet connection.';
}
