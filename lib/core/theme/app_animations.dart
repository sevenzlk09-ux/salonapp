import 'package:flutter/material.dart';

/// AppAnimations — Elite Cuts Design System
///
/// The splash screen communicates that Elite Cuts is unhurried and deliberate.
/// A luxury brand does NOT snap or pop — it fades, glows, and eases in slowly.
///
/// Design decisions:
///   [splashFadeIn]     — the logo and wordmark don't slam in. Slow 1200ms fade
///                        communicates confidence. The brand appears, not arrives.
///   [splashHoldDuration] — after fully visible, hold for 3s before navigating.
///   [standardFade]    — screen transitions use fade, not slides (slides feel cheap).
///   [microInteraction] — button presses and card taps respond in 150ms — snappy
///                        but not jumpy. Faster than transitions.
///   [goldShimmer]     — the gold gradient on the wordmark implies a shimmer
///                        animation potential. 2000ms loop, slow and elegant.
///
/// Curves:
///   easeOut  — default for entrances (elements slow down as they arrive)
///   easeIn   — for exits (elements accelerate as they leave)
///   easeInOut — for continuous/looping animations

abstract final class AppAnimations {
  // ── Durations ──────────────────────────────────────────────────────────────

  /// Micro — button press, icon state change
  static const Duration micro        = Duration(milliseconds: 150);

  /// Fast — hover states, chip selection
  static const Duration fast         = Duration(milliseconds: 200);

  /// Standard — list item fade, card transition
  static const Duration standard     = Duration(milliseconds: 300);

  /// Medium — screen route transition
  static const Duration medium       = Duration(milliseconds: 400);

  /// Slow — bottom sheet, modal entrance
  static const Duration slow         = Duration(milliseconds: 600);

  /// Splash logo fade-in — deliberate, unhurried luxury entrance
  static const Duration splashFadeIn = Duration(milliseconds: 1200);

  /// How long the fully-visible splash holds before auto-navigating
  static const Duration splashHold   = Duration(milliseconds: 3000);

  /// Total splash duration before navigation
  static const Duration splashTotal  = Duration(milliseconds: 4800);

  /// Gold shimmer loop duration
  static const Duration goldShimmer  = Duration(milliseconds: 2000);

  // ── Splash stagger durations (ISSUE-08: moved from inline values) ──────────

  /// Decorative top/bottom lines width expansion
  static const Duration splashLineExpand    = Duration(milliseconds: 800);

  /// Breathing glow pulse — one forward or reverse cycle
  static const Duration splashGlowPulse     = Duration(milliseconds: 4000);

  /// Logo and glow entrance delay from page mount
  static const Duration splashLogoDelay     = Duration(milliseconds: 300);

  /// Wordmark reveal duration
  static const Duration splashWordmarkReveal = Duration(milliseconds: 900);

  /// Tagline reveal duration
  static const Duration splashTaglineReveal  = Duration(milliseconds: 800);

  /// Stagger gap between logo start and wordmark start
  static const Duration splashWordmarkDelay  = Duration(milliseconds: 600);

  /// Stagger gap between wordmark start and tagline start
  static const Duration splashTaglineDelay   = Duration(milliseconds: 300);

  // ── Curves ─────────────────────────────────────────────────────────────────

  /// Default entrance curve — elements decelerate as they arrive
  static const Curve entrance        = Curves.easeOut;

  /// Exit curve — elements accelerate as they leave
  static const Curve exit            = Curves.easeIn;

  /// Smooth transition — used for bidirectional animations
  static const Curve smooth          = Curves.easeInOut;

  /// Elastic — used sparingly for delight moments (booking confirmation)
  static const Curve elastic         = Curves.elasticOut;

  /// Emphasized — Material 3's motion curve, used for large screen transitions
  static const Curve emphasized      = Curves.easeInOutCubicEmphasized;

  // ── Reusable Tween helpers ─────────────────────────────────────────────────

  /// Standard fade tween (0 → 1)
  static final Tween<double> fadeTween =
      Tween<double>(begin: 0.0, end: 1.0);

  /// Subtle lift tween — element slides up 20px as it fades in (splash style)
  static final Tween<Offset> liftTween =
      Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero);

  // ── Page transition builder ────────────────────────────────────────────────

  /// Fade transition — used for all GoRouter page transitions.
  /// Slides feel cheap for luxury; fades feel intentional.
  static Widget fadePageTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: entrance),
      child: child,
    );
  }
}
