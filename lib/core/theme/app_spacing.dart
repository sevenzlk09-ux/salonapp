/// AppSpacing — Elite Cuts Design System
///
/// Base unit: 4px (standard Material grid)
///
/// The splash screen informs our macro spacing:
/// - The decorative gold tick marks sit ~40px from the top and bottom edges
///   → establishing [screenPaddingV] = 40.
/// - The logo circle diameter is roughly 30% of screen width
///   → used to derive [logoSize] and surrounding vertical breathing room.
/// - The gap between the wordmark and tagline visually reads as ~8px → [xs].
/// - Overall the design breathes with generous vertical whitespace → luxury feel.

library;

abstract final class AppSpacing {
  // ── Base scale (4pt grid) ──────────────────────────────────────────────────
  static const double xxs = 2.0;
  static const double xs  = 4.0;
  static const double sm  = 8.0;
  static const double md  = 12.0;
  static const double lg  = 16.0;
  static const double xl  = 20.0;
  static const double xxl = 24.0;
  static const double x3l = 32.0;
  static const double x4l = 40.0;
  static const double x5l = 48.0;
  static const double x6l = 56.0;
  static const double x7l = 64.0;
  static const double x8l = 80.0;

  // ── Screen layout ──────────────────────────────────────────────────────────
  /// Horizontal padding for all full-width screen content
  static const double screenPaddingH = 24.0;

  /// Vertical padding — matches the gold tick mark inset from screen edges
  static const double screenPaddingV = 40.0;

  /// Bottom safe-area buffer for nav bar overlap
  static const double bottomNavBuffer = 80.0;

  // ── Component-specific ────────────────────────────────────────────────────
  static const double cardPadding     = 16.0;
  static const double cardPaddingLg   = 20.0;
  static const double listItemHeight  = 72.0;
  static const double listItemHeightLg = 88.0;
  static const double iconSize        = 24.0;
  static const double iconSizeSm      = 20.0;
  static const double iconSizeLg      = 32.0;
  static const double avatarSizeSm    = 40.0;
  static const double avatarSize      = 56.0;
  static const double avatarSizeLg    = 72.0;
  static const double buttonHeight    = 52.0;
  static const double buttonHeightSm  = 40.0;
  static const double inputHeight     = 52.0;
  static const double dividerThickness = 0.5;

  // ── Splash-specific ────────────────────────────────────────────────────────
  /// Logo circle diameter derived from ~30% of 390px design width
  static const double logoSize        = 120.0;
  static const double logoRingWidth   = 1.5;

  /// Gap between "ELITE CUTS" wordmark and tagline on splash
  static const double splashTextGap   = 8.0;

  /// Gap between logo and wordmark on splash
  static const double splashLogoWordmarkGap = 32.0;
}
