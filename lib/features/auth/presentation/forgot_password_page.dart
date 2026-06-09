import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/app_state_providers.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

/// ForgotPasswordPage — Premium Account Recovery Screen
///
/// Implements:
///   1. A floating radial gradient background.
///   2. Top back button navigation leading back to Login.
///   3. A custom-drawn pulsing gold key icon and concentric circles.
///   4. Bottom underline inputs with floating label transition.
///   5. Send Reset Link (8px radius) and Back to Sign In actions.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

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
    _emailController.dispose();
    super.dispose();
  }

  void _handleResetLink() {
    if (_formKey.currentState?.validate() ?? false) {
      context.goNamed('forgot_password_success');
    }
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
              // ── Background Atmosphere (Glow Elements) ─────────────────────────
              Positioned(
                top: -150,
                right: -150,
                child: Container(
                  width: 500,
                  height: 500,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.goldLight.withValues(alpha: 0.05),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 1.0],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -100,
                left: -100,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.goldLight.withValues(alpha: 0.05),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 1.0],
                    ),
                  ),
                ),
              ),

              // ── Scrollable Body Canvas ─────────────────────────────────────────
              SafeArea(
                child: SlideTransition(
                  position: _slideAnim,
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Top Bar Header
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.xs,
                          ),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () => context.pop(),
                                behavior: HitTestBehavior.opaque,
                                child: Padding(
                                  padding: EdgeInsets.all(AppSpacing.sm),
                                  child: Icon(
                                    Icons.arrow_back_rounded,
                                    color: AppColors.goldLight,
                                    size: 24,
                                  ),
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
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const SizedBox(height: AppSpacing.md),

                                  // Eye brow
                                  Text(
                                    'ACCOUNT RECOVERY',
                                    style: GoogleFonts.jost(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.goldLight,
                                      letterSpacing: 2.8,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),

                                  // Heading
                                  Text(
                                    'Reset Your Password',
                                    style: GoogleFonts.playfairDisplay(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.white,
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),

                                  // Description
                                  Text(
                                    "Enter the email address associated with your account and we'll send you a secure password reset link.",
                                    style: GoogleFonts.jost(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.white.withValues(alpha: 0.7),
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.x7l),

                                  // Custom Key pulsing illustration
                                  const Center(
                                    child: _PulsingKeyIllustration(),
                                  ),
                                  const SizedBox(height: AppSpacing.x7l),

                                  // Form Input
                                  Form(
                                    key: _formKey,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        // Underline Email address Input
                                        TextFormField(
                                          controller: _emailController,
                                          keyboardType: TextInputType.emailAddress,
                                          style: GoogleFonts.jost(
                                            color: AppColors.white,
                                            fontSize: 16,
                                          ),
                                          validator: (value) {
                                            if (value == null || value.isEmpty) {
                                              return 'Please enter your email address';
                                            }
                                            final emailRegex = RegExp(
                                                r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                                            if (!emailRegex.hasMatch(value)) {
                                              return 'Please enter a valid email address';
                                            }
                                            return null;
                                          },
                                          decoration: InputDecoration(
                                            labelText: 'EMAIL ADDRESS',
                                            labelStyle: GoogleFonts.jost(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.white
                                                  .withValues(alpha: 0.6),
                                              letterSpacing: 1.5,
                                            ),
                                            floatingLabelStyle: GoogleFonts.jost(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.goldLight,
                                              letterSpacing: 2.0,
                                            ),
                                            alignLabelWithHint: true,
                                            filled: false,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    vertical: 16),
                                            enabledBorder:
                                                UnderlineInputBorder(
                                              borderSide: BorderSide(
                                                color: AppColors.white30,
                                                width: 1.0,
                                              ),
                                            ),
                                            focusedBorder:
                                                UnderlineInputBorder(
                                              borderSide: BorderSide(
                                                color: AppColors.goldLight,
                                                width: 1.0,
                                              ),
                                            ),
                                            errorBorder: UnderlineInputBorder(
                                              borderSide: BorderSide(
                                                color: AppColors.error,
                                                width: 1.0,
                                              ),
                                            ),
                                            focusedErrorBorder:
                                                UnderlineInputBorder(
                                              borderSide: BorderSide(
                                                color: AppColors.error,
                                                width: 1.5,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 40),

                                        // Send Reset Link Action Button
                                        _ResetButton(
                                          onPressed: _handleResetLink,
                                        ),
                                        const SizedBox(height: AppSpacing.md),

                                        // Back to Sign In
                                        _BackToSignInButton(
                                          onPressed: () => context.pop(),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xl),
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
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── PULSING KEY ILLUSTRATION WIDGET ──────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _PulsingKeyIllustration extends StatefulWidget {
  const _PulsingKeyIllustration();

  @override
  State<_PulsingKeyIllustration> createState() =>
      _PulsingKeyIllustrationState();
}

class _PulsingKeyIllustrationState extends State<_PulsingKeyIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(260, 260),
          painter: _PulsingKeyIllustrationPainter(_animationController.value),
        );
      },
    );
  }
}

class _PulsingKeyIllustrationPainter extends CustomPainter {
  final double animationValue;

  _PulsingKeyIllustrationPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double cy = size.height / 2;
    final double baseRadius = 64.0;

    final goldColor = AppColors.goldLight;

    // 1. Animated Concentric Background Rings
    // Ring 1
    double p1 = animationValue;
    double r1 = baseRadius * (1.1 + 0.5 * p1);
    double o1 = 0.12 * (1.0 - p1);
    final ringPaint1 = Paint()
      ..color = goldColor.withValues(alpha: o1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(Offset(cx, cy), r1, ringPaint1);

    // Ring 2
    double p2 = (animationValue + 0.5) % 1.0;
    double r2 = baseRadius * (1.1 + 0.5 * p2);
    double o2 = 0.12 * (1.0 - p2);
    final ringPaint2 = Paint()
      ..color = goldColor.withValues(alpha: o2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(Offset(cx, cy), r2, ringPaint2);

    // 2. Luxury Glow Shadow behind base container
    final shadowPaint = Paint()
      ..color = goldColor.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28);
    canvas.drawCircle(Offset(cx, cy), baseRadius, shadowPaint);

    // 3. Middle Base Container
    final bgPaint = Paint()
      ..color = AppColors.backgroundWarm // bg-surface-container-low
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, cy), baseRadius, bgPaint);

    // 4. Middle Container Border
    final borderPaint = Paint()
      ..color = goldColor.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(Offset(cx, cy), baseRadius, borderPaint);

    // 5. Drawing floating and pulsing key
    // Compute gentle floating vertical translation offset
    final double floatY = 4.0 * math.sin(animationValue * 2 * math.pi);
    // Compute pulsing scale value for glow opacity
    final double pulse = (math.sin(animationValue * 2 * math.pi) + 1.0) / 2.0;

    canvas.save();
    canvas.translate(0, floatY);

    // Key Path Coordinates (Centered within CX, CY circle)
    final double cxK = cx - 14.0;
    final double cyK = cy;
    final double rOuter = 13.0;
    final double rInner = 5.0;

    final keyPath = Path();
    keyPath.fillType = PathFillType.evenOdd;

    // Outer head circle
    keyPath.addOval(Rect.fromCircle(center: Offset(cxK, cyK), radius: rOuter));
    // Inner head circle (hole)
    keyPath.addOval(Rect.fromCircle(center: Offset(cxK, cyK), radius: rInner));

    // stem shaft extending to the right
    final double stemLeft = cxK + rOuter - 1.5;
    final double stemRight = cx + 24.0;
    final double stemHeight = 4.0;
    final double stemTop = cyK - stemHeight / 2;

    keyPath.addRect(
      Rect.fromLTWH(stemLeft, stemTop, stemRight - stemLeft, stemHeight),
    );

    // Prongs/Teeth extending downwards
    final double prongWidth = 4.5;
    final double prongHeight = 7.0;
    final double prongTop = cyK + stemHeight / 2 - 0.5;

    // Prong 1
    keyPath.addRect(
      Rect.fromLTWH(
        stemRight - prongWidth * 2.5,
        prongTop,
        prongWidth,
        prongHeight,
      ),
    );
    // Prong 2
    keyPath.addRect(
      Rect.fromLTWH(
        stemRight - prongWidth,
        prongTop,
        prongWidth,
        prongHeight,
      ),
    );

    // Paint key glow
    final keyGlowPaint = Paint()
      ..color = goldColor.withValues(alpha: 0.3 * (1.0 + 0.4 * pulse))
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawPath(keyPath, keyGlowPaint);

    // Paint solid key
    final keyPaint = Paint()
      ..color = goldColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(keyPath, keyPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PulsingKeyIllustrationPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── RESET ACTION BUTTON WIDGET ───────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _ResetButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _ResetButton({required this.onPressed});

  @override
  State<_ResetButton> createState() => _ResetButtonState();
}

class _ResetButtonState extends State<_ResetButton> {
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
              'SEND RESET LINK',
              style: GoogleFonts.jost(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0B0B0B),
                letterSpacing: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── BACK TO SIGN IN TEXT BUTTON WIDGET ────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _BackToSignInButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _BackToSignInButton({required this.onPressed});

  @override
  State<_BackToSignInButton> createState() => _BackToSignInButtonState();
}

class _BackToSignInButtonState extends State<_BackToSignInButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: Container(
          width: double.infinity,
          height: 56, // h-14
          color: Colors.transparent, // expand hit region
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: GoogleFonts.jost(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _isHovered
                    ? AppColors.white
                    : AppColors.white.withValues(alpha: 0.65), // text-on-surface-variant
                letterSpacing: 2.0,
              ),
              child: const Text('BACK TO SIGN IN'),
            ),
          ),
        ),
      ),
    );
  }
}
