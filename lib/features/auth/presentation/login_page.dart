import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rootx/features/auth/presentation/providers/auth_provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/providers/app_state_providers.dart';

/// LoginPage — The premium login screen for Elite Cuts
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isLoading = false;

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
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      try {
        await ref.read(authRepositoryProvider).signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
        if (mounted) {
          context.goNamed('home');
        }
      } catch (e) {
        if (mounted) {
          String errorMessage = e.toString();
          if (errorMessage.contains('AuthException')) {
            errorMessage = errorMessage.replaceAll('AuthException: ', '');
          } else if (errorMessage.contains('Invalid login credentials')) {
            errorMessage = 'The email or password you entered is incorrect. Please try again.';
          }

          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: AppColors.backgroundSheet,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: Text(
                'Sign In Failed',
                style: GoogleFonts.playfairDisplay(
                  color: AppColors.goldLight,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Text(
                errorMessage,
                style: GoogleFonts.jost(color: AppColors.white),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'OK',
                    style: GoogleFonts.jost(
                      color: AppColors.goldLight,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(themeModeProvider);
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          // ── Scrollable Form Canvas ──────────────────────────────────────────
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Hero Section (Top 40%)
                  SizedBox(
                    height: screenHeight * 0.40,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Image.network(
                            'https://lh3.googleusercontent.com/aida-public/AB6AXuB27rZ8mmF7ExDhw7cOJsrzLSreVTW3W6wKDNCXgnsp1940Rbp1eaC1i2b1wR4yO-k1C4JRCTn5y1wuJod5niweAVvF7hqHfEsf9P3Tts6hu4YsvIsFQLSbICREG4DVxMB2zmMbS9tuBfSmV3BJAF6hC8SZFB463KtzjTcQ6e5xr-6NZfuyOyMWiV-jjNfqLC6XlfdjRidYpjkZlowwOyXDaOjNDrfoSNjhGsSXGxCHHA5tSuUoGun5iRhQthMwMVUSy9OtBCDaTVwF',
                            fit: BoxFit.cover,
                            color: AppColors.isDarkMode
                                ? null
                                : Colors.white.withValues(alpha: 0.20),
                            colorBlendMode: AppColors.isDarkMode
                                ? null
                                : BlendMode.lighten,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(color: AppColors.backgroundBase),
                          ),
                        ),
                        // Theme-aware gradient overlay — dark scrim in dark, soft cream wash in light
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: AppColors.isDarkMode
                                    ? [
                                        AppColors.backgroundDark.withValues(alpha: 0.0),
                                        AppColors.backgroundDark.withValues(alpha: 0.6),
                                        AppColors.backgroundDark,
                                      ]
                                    : [
                                        const Color(0xFFFAF9F6).withValues(alpha: 0.05),
                                        const Color(0xFFFAF9F6).withValues(alpha: 0.40),
                                        AppColors.backgroundDark,
                                      ],
                                stops: const [0.0, 0.60, 1.0],
                              ),
                            ),
                          ),
                        ),
                        // Brand Overlay Title
                        SafeArea(
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(top: AppSpacing.md),
                              child: Text(
                                'ELITE CUTS',
                                style: GoogleFonts.playfairDisplay(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.goldLight,
                                  letterSpacing: 4.0,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withValues(alpha: 0.6),
                                      blurRadius: 16,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bottom content area
                  Transform.translate(
                    offset: const Offset(0, -20),
                    child: SlideTransition(
                      position: _slideAnim,
                      child: FadeTransition(
                        opacity: _fadeAnim,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.screenPaddingH,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header
                              Text(
                                'WELCOME BACK',
                                style: GoogleFonts.jost(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.goldLight,
                                  letterSpacing: 2.8,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Your Chair Awaits',
                                style: GoogleFonts.playfairDisplay(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.white,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Sign in to manage appointments and continue your Elite Cuts experience.',
                                style: GoogleFonts.jost(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.white.withValues(alpha: 0.6),
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),

                              // Form
                              Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Email Field
                                    Text(
                                      'EMAIL ADDRESS',
                                      style: GoogleFonts.jost(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.white.withValues(alpha: 0.6),
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    TextFormField(
                                      controller: _emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      style: GoogleFonts.jost(
                                        color: AppColors.white,
                                        fontSize: 15,
                                      ),
                                      decoration: _inputDecoration(
                                        hintText: 'e.g. julian@elitecuts.com',
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter your email';
                                        }
                                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
                                          return 'Please enter a valid email address';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: AppSpacing.lg),

                                    // Password Field
                                    Text(
                                      'PASSWORD',
                                      style: GoogleFonts.jost(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.white.withValues(alpha: 0.6),
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    TextFormField(
                                      controller: _passwordController,
                                      obscureText: !_isPasswordVisible,
                                      style: GoogleFonts.jost(
                                        color: AppColors.white,
                                        fontSize: 15,
                                      ),
                                      decoration: _inputDecoration(
                                        hintText: '••••••••',
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _isPasswordVisible
                                                ? Icons.visibility_off_rounded
                                                : Icons.visibility_rounded,
                                            color: AppColors.white.withValues(alpha: 0.6),
                                            size: 20,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _isPasswordVisible = !_isPasswordVisible;
                                            });
                                          },
                                        ),
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter your password';
                                        }
                                        if (value.length < 6) {
                                          return 'Password must be at least 6 characters';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: AppSpacing.sm),

                                    // Forgot Password
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: () =>
                                            context.pushNamed('forgot_password'),
                                        style: TextButton.styleFrom(
                                          padding: EdgeInsets.zero,
                                          minimumSize: const Size(50, 30),
                                        ),
                                        child: Text(
                                          'Forgot Password?',
                                          style: GoogleFonts.jost(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.goldLight,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),

                                    // Sign In Button
                                    _SignInButton(
                                      isLoading: _isLoading,
                                      onPressed: _handleSignIn,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),

                              // Divider
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      height: 0.5,
                                      color: AppColors.isDarkMode
                                          ? const Color(0xFFFFFFFF).withValues(alpha: 0.15)
                                          : const Color(0xFF141414).withValues(alpha: 0.2),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.md,
                                    ),
                                    child: Text(
                                      'OR CONTINUE WITH',
                                      style: GoogleFonts.jost(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.isDarkMode
                                            ? const Color(0xFFFFFFFF).withValues(alpha: 0.4)
                                            : const Color(0xFF141414).withValues(alpha: 0.5),
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Container(
                                      height: 0.5,
                                      color: AppColors.isDarkMode
                                          ? const Color(0xFFFFFFFF).withValues(alpha: 0.15)
                                          : const Color(0xFF141414).withValues(alpha: 0.2),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xl),

                              // Social Actions
                              _SocialButton(
                                iconPainter: _GoogleIconPainter(),
                                label: 'Continue with Google',
                                onPressed: () => context.goNamed('home'),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              _SocialButton(
                                iconPainter: _AppleIconPainter(),
                                label: 'Continue with Apple',
                                onPressed: () => context.goNamed('home'),
                              ),
                              const SizedBox(height: AppSpacing.md),

                              // Guest Entry
                              Center(
                                child: TextButton(
                                  onPressed: () => context.goNamed('home'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.white.withValues(alpha: 0.6),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.lg,
                                      vertical: AppSpacing.md,
                                    ),
                                  ),
                                  child: Text(
                                    'Continue as Guest',
                                    style: GoogleFonts.jost(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),

                              // Sign Up Footer Link
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'New to Elite Cuts? ',
                                    style: GoogleFonts.jost(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.isDarkMode
                                          ? const Color(0xFFFFFFFF).withValues(alpha: 0.6)
                                          : const Color(0xFF141414).withValues(alpha: 0.7),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => context.goNamed('signup'),
                                    child: Text(
                                      'Create Account',
                                      style: GoogleFonts.jost(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.goldLight,
                                        decoration: TextDecoration.underline,
                                        decorationColor: AppColors.goldLight.withValues(alpha: 0.3),
                                        decorationThickness: 1.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({required String hintText, Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.jost(
        color: AppColors.white.withValues(alpha: 0.25),
        fontSize: 15,
      ),
      filled: true,
      fillColor: AppColors.backgroundWarm, // bg-surface-container-low
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      suffixIcon: suffixIcon,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16), // rounded-xl from design.md
        borderSide: BorderSide(
          color: AppColors.white.withValues(alpha: 0.1),
          width: 1.0,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: AppColors.goldLight,
          width: 1.0,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: AppColors.error,
          width: 1.0,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: AppColors.error,
          width: 1.5,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── SIGN IN BUTTON WIDGET ────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _SignInButton extends StatefulWidget {
  final VoidCallback onPressed;
  final bool isLoading;

  const _SignInButton({required this.onPressed, this.isLoading = false});

  @override
  State<_SignInButton> createState() => _SignInButtonState();
}

class _SignInButtonState extends State<_SignInButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.isLoading ? null : (_) => setState(() => _scale = 0.97),
      onTapUp: widget.isLoading ? null : (_) {
        setState(() => _scale = 1.0);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: widget.isLoading ? 1.0 : _scale,
        duration: const Duration(milliseconds: 150),
        child: Container(
          width: double.infinity,
          height: AppSpacing.buttonHeight + 4, // 56px height
          decoration: BoxDecoration(
            color: widget.isLoading ? AppColors.goldLight.withValues(alpha: 0.7) : AppColors.goldLight,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.goldLight.withValues(alpha: 0.15),
                blurRadius: 24,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: widget.isLoading
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: const Color(0xFF0B0B0B),
                      strokeWidth: 2.5,
                    ),
                  )
                : Text(
                    'Sign In',
                    style: GoogleFonts.jost(
                      fontSize: 15,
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
// ── SOCIAL AUTH BUTTON WIDGET ────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _SocialButton extends StatefulWidget {
  final CustomPainter iconPainter;
  final String label;
  final VoidCallback onPressed;

  const _SocialButton({
    required this.iconPainter,
    required this.label,
    required this.onPressed,
  });

  @override
  State<_SocialButton> createState() => _SocialButtonState();
}

class _SocialButtonState extends State<_SocialButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.97),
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
          height: AppSpacing.buttonHeight + 4, // 56px height
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.white.withValues(alpha: 0.1),
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomPaint(
                size: const Size(20, 20),
                painter: widget.iconPainter,
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                widget.label,
                style: GoogleFonts.jost(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── GOOGLE LOGO PAINTER ──────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _GoogleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.white
      ..style = PaintingStyle.fill;

    // Scale SVG path coordinates to fit box size (24x24 scale down to size)
    final double scale = size.width / 24.0;
    canvas.scale(scale, scale);

    // Google Path 1
    final path1 = Path()
      ..moveTo(22.56, 12.25)
      ..cubicTo(22.56, 11.47, 22.49, 10.72, 22.36, 10.0)
      ..lineTo(12, 10.0)
      ..lineTo(12, 14.26)
      ..lineTo(17.92, 14.26)
      ..cubicTo(17.66, 15.63, 16.88, 16.79, 15.71, 17.57)
      ..lineTo(15.71, 20.34)
      ..lineTo(19.28, 20.34)
      ..cubicTo(21.36, 18.42, 22.56, 15.6, 22.56, 12.25)
      ..close();

    // Google Path 2
    final path2 = Path()
      ..moveTo(12, 23)
      ..cubicTo(14.97, 23, 17.46, 22.02, 19.28, 20.34)
      ..lineTo(15.71, 17.57)
      ..cubicTo(14.73, 18.23, 13.48, 18.63, 12, 18.63)
      ..cubicTo(9.14, 18.63, 6.71, 16.7, 5.84, 14.1)
      ..lineTo(2.18, 14.1)
      ..lineTo(2.18, 16.94)
      ..cubicTo(3.99, 20.53, 7.7, 23, 12, 23)
      ..close();

    // Google Path 3
    final path3 = Path()
      ..moveTo(5.84, 14.09)
      ..cubicTo(5.62, 13.43, 5.49, 12.73, 5.49, 12)
      ..cubicTo(5.49, 11.27, 5.62, 10.57, 5.84, 9.91)
      ..lineTo(5.84, 7.07)
      ..lineTo(2.18, 7.07)
      ..cubicTo(1.43, 8.55, 1, 10.22, 1, 12)
      ..cubicTo(1, 13.78, 1.43, 15.45, 2.18, 16.93)
      ..lineTo(5.03, 14.71)
      ..lineTo(5.84, 14.09)
      ..close();

    // Google Path 4
    final path4 = Path()
      ..moveTo(12, 5.38)
      ..cubicTo(13.62, 5.38, 15.06, 5.94, 16.21, 7.02)
      ..lineTo(19.36, 3.87)
      ..cubicTo(17.45, 2.09, 14.97, 1, 12, 1)
      ..cubicTo(7.7, 1, 3.99, 3.47, 2.18, 7.07)
      ..lineTo(5.84, 9.91)
      ..cubicTo(6.71, 7.31, 9.14, 5.38, 12, 5.38)
      ..close();

    canvas.drawPath(path1, paint);
    canvas.drawPath(path2, paint);
    canvas.drawPath(path3, paint);
    canvas.drawPath(path4, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// ── APPLE LOGO PAINTER ───────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _AppleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.white
      ..style = PaintingStyle.fill;

    final double scale = size.width / 24.0;
    canvas.scale(scale, scale);

    // Apple Path 1
    final path1 = Path()
      ..moveTo(17.05, 20.28)
      ..cubicTo(16.09, 21.23, 15.01, 22.43, 13.39, 22.43)
      ..cubicTo(11.79, 22.43, 11.29, 21.48, 9.54, 21.48)
      ..cubicTo(7.79, 21.48, 7.22, 22.41, 5.7, 22.43)
      ..cubicTo(4.15, 22.46, 3.02, 21.3, 2.06, 20.28)
      ..cubicTo(0.1, 18.25, -1.17, 14.2, 1.0, 10.3)
      ..cubicTo(1.96, 8.58, 3.62, 7.5, 5.45, 7.5)
      ..cubicTo(6.88, 7.5, 7.95, 8.37, 8.97, 8.37)
      ..cubicTo(9.99, 8.37, 11.34, 7.35, 13.02, 7.35)
      ..cubicTo(14.59, 7.35, 16.05, 8.08, 17.02, 9.3)
      ..cubicTo(13.79, 10.93, 14.29, 15.43, 17.5, 16.67)
      ..cubicTo(16.62, 18.27, 15.58, 19.77, 15.05, 20.28)
      ..close();

    // Apple Path 2
    final path2 = Path()
      ..moveTo(13.2, 4.2)
      ..cubicTo(14.08, 3.15, 14.7, 1.7, 14.53, 0.2)
      ..cubicTo(13.26, 0.25, 11.71, 1.05, 10.8, 2.1)
      ..cubicTo(9.8, 3.02, 9.1, 4.55, 9.27, 6.0)
      ..cubicTo(10.72, 6.12, 12.12, 5.25, 13.2, 4.2)
      ..close();

    canvas.drawPath(path1, paint);
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
