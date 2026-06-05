import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// SplashDecorativeLine
///
/// The thin gold horizontal lines visible at the top and bottom of the splash.
/// They animate by expanding their width from 0 to [maxWidth].
///
/// From the image:
///   - Length roughly 40px (short tick mark)
///   - Colour: goldMuted (#A0874A) — not the bright gold, a softer decorative tone
///   - Thickness: 1px
///   - Centred horizontally

class SplashDecorativeLine extends StatelessWidget {
  final Animation<double> widthAnimation;

  /// Max visual width of the line in logical pixels
  final double maxWidth;

  const SplashDecorativeLine({
    super.key,
    required this.widthAnimation,
    this.maxWidth = 40.0,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widthAnimation,
      builder: (context, child) => Container(
        width: widthAnimation.value * maxWidth,
        height: 1.0,
        color: AppColors.goldLight,
      ),
    );
  }
}
