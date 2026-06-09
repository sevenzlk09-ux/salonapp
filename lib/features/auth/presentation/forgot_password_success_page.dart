import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/app_state_providers.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

/// ForgotPasswordSuccessPage — The premium Account Recovery Success Screen
///
/// Implements:
///   1. Header with back navigation and centered "ELITE CUTS" serif branding.
///   2. Bounce-scale gold checkmark illustration (`_BounceScaleCheckmark`).
///   3. Large serif title "Check Your Email" and helper paragraph text.
///   4. Standard gold CTA button ("Back to Sign In") and resend email footer link.
///   5. Premium vertical gradient branding line.
///   6. Fixed bottom navigation bar with blur backdrop containing Login and Support options.
class ForgotPasswordSuccessPage extends StatefulWidget {
  const ForgotPasswordSuccessPage({super.key});

  @override
  State<ForgotPasswordSuccessPage> createState() =>
      _ForgotPasswordSuccessPageState();
}

class _ForgotPasswordSuccessPageState extends State<ForgotPasswordSuccessPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnim = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0.0, 0.04),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleResendLink() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Recovery email resent!',
          style: GoogleFonts.jost(
            color: AppColors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.backgroundCard,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: AppColors.goldLight.withValues(alpha: 0.3), width: 1.0),
        ),
      ),
    );
  }

  void _handleSupportContact() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Support Desk: support@elitecuts.com',
          style: GoogleFonts.jost(
            color: AppColors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.backgroundCard,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: AppColors.goldLight.withValues(alpha: 0.3), width: 1.0),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        ref.watch(themeModeProvider);
        return Scaffold(
          backgroundColor: AppColors.backgroundDark,
          body: Stack(
            children: [
              // ── Ambient Background Atmosphere (Radial Glows) ───────────────────
              Positioned(
                top: 100,
                left: -100,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.goldLight.withValues(alpha: 0.04),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 150,
                right: -100,
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.goldLight.withValues(alpha: 0.04),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // ── Scrollable Body Area ───────────────────────────────────────────
              SafeArea(
                child: SlideTransition(
                  position: _slideAnim,
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Top App Header
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.xs,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Back Button (Left Align)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: GestureDetector(
                                  onTap: () => context.goNamed('login'),
                                  behavior: HitTestBehavior.opaque,
                                  child: Padding(
                                    padding: EdgeInsets.all(AppSpacing.sm),
                                    child: Icon(
                                      Icons.arrow_back_rounded,
                                      color: AppColors.white,
                                      size: 24,
                                    ),
                                  ),
                                ),
                              ),
                              // Branding Title (Center)
                              Text(
                                'ELITE CUTS',
                                style: GoogleFonts.playfairDisplay(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.goldLight,
                                  letterSpacing: 2.0,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Expanded(
                          child: SingleChildScrollView(
                            physics: const ClampingScrollPhysics(),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.screenPaddingH,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const SizedBox(height: 48), // Padding top 12

                                  // Success checkmark visual element
                                  const _BounceScaleCheckmark(),
                                  const SizedBox(height: AppSpacing.x3l),

                                  // Header Title
                                  Text(
                                    'Check Your Email',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.playfairDisplay(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.white,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),

                                  // Description Paragraph
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: Text(
                                      "We've sent a password reset link to your email address. Follow the instructions to create a new password.",
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.jost(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.white.withValues(alpha: 0.65),
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.x7l), // section gap

                                  // Back to Sign In button
                                  _BackToSignInButton(
                                    onPressed: () => context.goNamed('login'),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),

                                  // Resend Link Text Line
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Didn't receive the email? ",
                                        style: GoogleFonts.jost(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.white.withValues(alpha: 0.5),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: _handleResendLink,
                                        child: Text(
                                          'Resend link',
                                          style: GoogleFonts.jost(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.goldLight,
                                            decoration: TextDecoration.underline,
                                            decorationColor: AppColors.goldLight
                                                .withValues(alpha: 0.3),
                                            decorationThickness: 1.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.x7l),

                                  // Vertical line decoration branding
                                  Container(
                                    width: 1,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          AppColors.goldLight.withValues(alpha: 0.15),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 96), // Extra bottom padding
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Fixed Bottom Navigation Bar (Glassmorphic Backdrop Blur) ────────
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: ClipRect(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.backgroundCard.withValues(alpha: 0.8), // low container background
                      border: Border(
                        top: BorderSide(
                          color: AppColors.white10,
                          width: 0.5,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          // Login Action
                          _BottomNavAction(
                            icon: Icons.login_rounded,
                            label: 'Login',
                            onPressed: () => context.goNamed('login'),
                          ),
                          // Support Action
                          _BottomNavAction(
                            icon: Icons.support_agent_rounded,
                            label: 'Support',
                            onPressed: _handleSupportContact,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── BOUNCE SCALE CHECKMARK WIDGET ────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _BounceScaleCheckmark extends StatefulWidget {
  const _BounceScaleCheckmark();

  @override
  State<_BounceScaleCheckmark> createState() => _BounceScaleCheckmarkState();
}

class _BounceScaleCheckmarkState extends State<_BounceScaleCheckmark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _scaleController,
        curve: Curves.easeOutBack, // premium overshoot bounce curve
      ),
    );

    // Trigger scale animation shortly after build mounting
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) {
        _scaleController.forward();
      }
    });
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Atmospheric blur glow
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.goldLight.withValues(alpha: 0.04),
            ),
          ),
          // Main ring outer container
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.goldLight.withValues(alpha: 0.3),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldLight.withValues(alpha: 0.15),
                  blurRadius: 32,
                  spreadRadius: 2,
                ),
              ],
              color: AppColors.backgroundCard, // low surface tier base
            ),
            child: Icon(
              Icons.check_circle_rounded,
              size: 48,
              color: AppColors.goldLight,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── BACK TO SIGN IN CTA BUTTON WIDGET ────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _BackToSignInButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _BackToSignInButton({required this.onPressed});

  @override
  State<_BackToSignInButton> createState() => _BackToSignInButtonState();
}

class _BackToSignInButtonState extends State<_BackToSignInButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.98),
      onTapUp: (_) {
        setState(() => _scale = 1.0);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 150),
        child: Container(
          width: double.infinity,
          height: 56, // h-14
          decoration: BoxDecoration(
            color: AppColors.goldLight,
            borderRadius: BorderRadius.circular(8), // rounded-lg
            boxShadow: [
              BoxShadow(
                color: AppColors.goldLight.withValues(alpha: 0.1),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
              'Back to Sign In',
              style: GoogleFonts.jost(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0B0B0B),
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── BOTTOM NAV ACTION ITEM WIDGET ────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _BottomNavAction extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _BottomNavAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  State<_BottomNavAction> createState() => _BottomNavActionState();
}

class _BottomNavActionState extends State<_BottomNavAction> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: Container(
          color: Colors.transparent, // expand tap area
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  color: _isHovered
                      ? AppColors.goldLight
                      : AppColors.white.withValues(alpha: 0.65), // text-on-surface-variant
                ),
                child: Icon(
                  widget.icon,
                  size: 24,
                  color: _isHovered
                      ? AppColors.goldLight
                      : AppColors.white.withValues(alpha: 0.65),
                ),
              ),
              const SizedBox(height: 4),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: GoogleFonts.jost(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _isHovered
                      ? AppColors.goldLight
                      : AppColors.white.withValues(alpha: 0.65),
                ),
                child: Text(widget.label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
