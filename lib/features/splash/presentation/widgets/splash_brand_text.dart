import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';

/// SplashBrandText
///
/// Renders "ELITE CUTS" and the tagline with staggered reveal animations.
///
/// Animation pattern from the design:
///   - Both lines fade in from a slight vertical offset (lift effect).
///   - Tagline is delayed relative to the wordmark — staggered entrance.
///   - Lift distances are subtle (12px wordmark, 8px tagline) — luxury restraint.
///
/// ISSUE-04 FIX — Animation performance:
///   [FadeTransition] replaces [Opacity] at both call sites.
///   [FadeTransition] is a render-object-level widget that composites on the
///   GPU without triggering a per-frame raster pass. The [Transform.translate]
///   for the lift effect remains inside [AnimatedBuilder] since it reads the
///   animation value directly.
///
/// ISSUE-17 FIX — Accessibility:
///   [Semantics] labels added to wordmark and tagline so screen readers
///   can announce the brand name and tagline as they appear.

class SplashBrandText extends StatelessWidget {
  /// Drives the wordmark fade and lift.
  final Animation<double> wordmarkAnimation;

  /// Delayed — starts after the wordmark is mostly visible.
  final Animation<double> taglineAnimation;

  const SplashBrandText({
    super.key,
    required this.wordmarkAnimation,
    required this.taglineAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── "ELITE CUTS" wordmark ────────────────────────────────────────
        // ISSUE-04: FadeTransition replaces Opacity(opacity: anim.value).
        // ISSUE-17: Semantics label for screen readers.
        FadeTransition(
          opacity: wordmarkAnimation,
          child: AnimatedBuilder(
            animation: wordmarkAnimation,
            builder: (_, child) => Transform.translate(
              // Lift: slides up 12px as opacity goes 0→1 (luxury restraint).
              offset: Offset(0, 12 * (1.0 - wordmarkAnimation.value)),
              child: child,
            ),
            child: Semantics(
              label: AppStrings.brandName,
              child: ShaderMask(
                shaderCallback: (bounds) =>
                    AppColors.goldGradient.createShader(bounds),
                child: Text(
                  AppStrings.brandName,
                  // ShaderMask requires white — gradient is applied via shader.
                  style: AppTypography.displayLarge.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.splashTextGap),

        // ── Tagline ───────────────────────────────────────────────────────
        // ISSUE-04: FadeTransition replaces Opacity(opacity: anim.value).
        // ISSUE-17: Semantics label for screen readers.
        FadeTransition(
          opacity: taglineAnimation,
          child: AnimatedBuilder(
            animation: taglineAnimation,
            builder: (_, child) => Transform.translate(
              // Lift: slides up 8px as opacity goes 0→1.
              offset: Offset(0, 8 * (1.0 - taglineAnimation.value)),
              child: child,
            ),
            child: Semantics(
              label: AppStrings.splashTagline,
              child: Text(
                AppStrings.splashTagline,
                style: AppTypography.tagline,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
