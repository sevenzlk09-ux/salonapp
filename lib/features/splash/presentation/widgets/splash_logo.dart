import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// SplashLogo
///
/// Renders the Elite Cuts circular logo mark with:
///   1. Soft radial gold glow behind it (breathing animation, infinite loop)
///   2. Gold gradient ring around the circle
///   3. The "E" monogram inside — built in Flutter via CustomPainter.
///      When the real logo PNG is available at assets/images/logo.png,
///      swap [_MonogramE] for Image.asset(AppConstants.logoPath).
///
/// ISSUE-04 FIX — Animation performance:
///   [FadeTransition] replaces [Opacity] for the logo entrance fade.
///   [FadeTransition] is composited on the GPU — it does not trigger
///   a raster layer rebuild on every frame, unlike [Opacity] which
///   forces a compositing pass each tick. The scale still uses
///   [Transform.scale] inside an [AnimatedBuilder] scoped only to
///   [scaleAnimation] and [glowAnimation], keeping the fade fully
///   on the render thread.
///
/// ISSUE-07 FIX — Hardcoded Color values:
///   [AppColors.backgroundWarm] and [AppColors.splashBackground] replace
///   the inline Color(0xFF1A1610) and Color(0xFF0B0B0B) values.

class SplashLogo extends StatelessWidget {
  final Animation<double> fadeAnimation;
  final Animation<double> scaleAnimation;
  final Animation<double> glowAnimation;

  const SplashLogo({
    super.key,
    required this.fadeAnimation,
    required this.scaleAnimation,
    required this.glowAnimation,
  });

  @override
  Widget build(BuildContext context) {
    // ISSUE-04: FadeTransition operates at the GPU compositing layer.
    // It does not trigger per-frame rasterisation unlike Opacity(opacity: anim.value).
    return FadeTransition(
      opacity: fadeAnimation,
      child: AnimatedBuilder(
        // Only the scale + glow animations drive rebuilds inside this scope.
        // The fade is handled by FadeTransition above — zero overlap.
        animation: Listenable.merge([scaleAnimation, glowAnimation]),
        builder: (context, child) {
          return Transform.scale(
            scale: scaleAnimation.value,
            child: SizedBox(
              width: AppSpacing.logoSize + 80,
              height: AppSpacing.logoSize + 80,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // ── Glow layer (behind everything) ──────────────────────
                  _buildGlow(),
                  // ── Ring + monogram ──────────────────────────────────────
                  _buildRingAndMonogram(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGlow() {
    // Breathing: opacity oscillates between 0.12 and 0.28
    final glowOpacity = 0.12 + (glowAnimation.value * 0.16);
    final glowSize = AppSpacing.logoSize + 60 + (glowAnimation.value * 20);

    return Container(
      width: glowSize,
      height: glowSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.goldLight.withValues(alpha: glowOpacity),
            blurRadius: 60,
            spreadRadius: 20,
          ),
          BoxShadow(
            color: AppColors.goldMid.withValues(alpha: glowOpacity * 0.5),
            blurRadius: 100,
            spreadRadius: 30,
          ),
        ],
      ),
    );
  }

  Widget _buildRingAndMonogram() {
    return Container(
      width: AppSpacing.logoSize,
      height: AppSpacing.logoSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.transparent,
        border: Border.all(
          color: AppColors.goldMid,
          width: AppSpacing.logoRingWidth,
        ),
        // ISSUE-07: AppColors tokens replace inline Color() values.
        gradient: const RadialGradient(
          center: Alignment.center,
          radius: 0.9,
          colors: [
            AppColors.backgroundWarm,     // warm centre — was Color(0xFF1A1610)
            AppColors.splashBackground,   // dark edge  — was Color(0xFF0B0B0B)
          ],
        ),
      ),
      child: const Center(child: _MonogramE()),
    );
  }
}

/// _MonogramE
///
/// The stylised "E" letterform inside the logo circle.
/// CustomPainter replicates the curl/flourish visible in the splash image.
/// Gold gradient applied via shader — colours reference [AppColors].
class _MonogramE extends StatelessWidget {
  const _MonogramE();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // ── Decorative golden crescent arc around the E ────────────────────
          Positioned.fill(
            child: CustomPaint(painter: _EMonogramPainter()),
          ),
          // ── Elegant, high-contrast serif "E" letterform ────────────────────
          ShaderMask(
            shaderCallback: (bounds) =>
                AppColors.goldGradient.createShader(bounds),
            child: Text(
              'E',
              style: GoogleFonts.playfairDisplay(
                fontSize: 44,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EMonogramPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Gold gradient shader — references AppColors, no raw hex.
    const gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [AppColors.goldLight, AppColors.goldMid, AppColors.goldDark],
      stops: [0.0, 0.5, 1.0],
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final double w = size.width;
    final double h = size.height;

    // ── Curl flourish at bottom bar end (left-facing crescent swoop) ──────────
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.72, h * 0.92)
        ..cubicTo(
          w * 0.80, h * 0.92,
          w * 0.84, h * 0.84,
          w * 0.78, h * 0.78,
        ),
      paint,
    );

    // ── Decorative arc above the E (crescent flourish) ───────────────────────
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.55, h * 0.22)
        ..cubicTo(
          w * 0.75, h * 0.18,
          w * 0.88, h * 0.28,
          w * 0.82, h * 0.42,
        ),
      Paint()
        ..shader = gradient.createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
