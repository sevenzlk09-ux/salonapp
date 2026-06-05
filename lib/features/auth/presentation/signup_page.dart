import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

/// SignupPage — Premium registration screen for Elite Cuts
///
/// Implements the high-contrast editorial look with:
///   1. Sharp (0px radius) input fields with a subtle gold border.
///   2. Sharp gold call-to-action button that scales down on click.
///   3. A custom checkbox for terms agreement.
///   4. Smooth scrollable single-column layout with safe-area paddings.
///   5. Fade-slide entrance animation on mount.
class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _agreeToTerms = false;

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
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.splashBackground,
      body: SafeArea(
        child: SlideTransition(
          position: _slideAnim,
          child: FadeTransition(
            opacity: _fadeAnim,
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPaddingH,
                  vertical: AppSpacing.x4l,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                      // Header Section
                      Text(
                        'BECOME A MEMBER',
                        style: GoogleFonts.jost(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.goldLight,
                          letterSpacing: 2.8,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Join The Elite',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 32,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Create your account to access premium grooming experiences and effortless booking.',
                        style: GoogleFonts.jost(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: AppColors.white.withValues(alpha: 0.7),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x3l),

                      // Registration Form
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Full Name
                            _buildFieldLabel('Full Name'),
                            TextFormField(
                              controller: _nameController,
                              style: GoogleFonts.jost(
                                color: AppColors.white,
                                fontSize: 15,
                              ),
                              decoration: _sharpInputDecoration(
                                hintText: 'Alexander Sterling',
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),

                            // Email Address
                            _buildFieldLabel('Email Address'),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: GoogleFonts.jost(
                                color: AppColors.white,
                                fontSize: 15,
                              ),
                              decoration: _sharpInputDecoration(
                                hintText: 'alexander@luxury.com',
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),

                            // Phone Number
                            _buildFieldLabel('Phone Number'),
                            TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              style: GoogleFonts.jost(
                                color: AppColors.white,
                                fontSize: 15,
                              ),
                              decoration: _sharpInputDecoration(
                                hintText: '+1 (555) 000-0000',
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),

                            // Password
                            _buildFieldLabel('Password'),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: true,
                              style: GoogleFonts.jost(
                                color: AppColors.white,
                                fontSize: 15,
                              ),
                              decoration: _sharpInputDecoration(
                                hintText: '••••••••',
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),

                            // Confirm Password
                            _buildFieldLabel('Confirm Password'),
                            TextFormField(
                              controller: _confirmPasswordController,
                              obscureText: true,
                              style: GoogleFonts.jost(
                                color: AppColors.white,
                                fontSize: 15,
                              ),
                              decoration: _sharpInputDecoration(
                                hintText: '••••••••',
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),

                            // Terms checkbox row
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: Checkbox(
                                    value: _agreeToTerms,
                                    onChanged: (val) {
                                      setState(() {
                                        _agreeToTerms = val ?? false;
                                      });
                                    },
                                    activeColor: AppColors.goldLight,
                                    checkColor: AppColors.backgroundDark,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.zero,
                                    ),
                                    side: BorderSide(
                                      color: AppColors.goldLight.withValues(alpha: 0.4),
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: RichText(
                                    text: TextSpan(
                                      style: GoogleFonts.jost(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.white.withValues(alpha: 0.7),
                                        height: 1.4,
                                      ),
                                      children: [
                                        const TextSpan(
                                          text: 'I agree to the ',
                                        ),
                                        TextSpan(
                                          text: 'Terms of Service',
                                          style: GoogleFonts.jost(
                                            color: AppColors.goldLight,
                                            decoration: TextDecoration.underline,
                                            decorationColor: AppColors.goldLight.withValues(alpha: 0.3),
                                          ),
                                        ),
                                        const TextSpan(
                                          text: ' and ',
                                        ),
                                        TextSpan(
                                          text: 'Privacy Policy',
                                          style: GoogleFonts.jost(
                                            color: AppColors.goldLight,
                                            decoration: TextDecoration.underline,
                                            decorationColor: AppColors.goldLight.withValues(alpha: 0.3),
                                          ),
                                        ),
                                        const TextSpan(
                                          text: '.',
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.x3l),

                            // Submit button (CREATE ACCOUNT)
                            _CreateAccountButton(
                              onPressed: () => context.goNamed('home'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x7l),

                      // Footer
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account? ',
                            style: GoogleFonts.jost(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color: AppColors.white.withValues(alpha: 0.6),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.goNamed('login'),
                            child: Text(
                              'Sign In',
                              style: GoogleFonts.jost(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.goldLight,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.jost(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.white.withValues(alpha: 0.6),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  InputDecoration _sharpInputDecoration({required String hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.jost(
        color: AppColors.white.withValues(alpha: 0.25),
        fontSize: 15,
      ),
      filled: true,
      fillColor: const Color(0xFF1F1F1F),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero, // Sharp corners
        borderSide: BorderSide(
          color: AppColors.goldLight.withValues(alpha: 0.2), // gold-border
          width: 1.0,
        ),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(
          color: AppColors.goldLight, // gold-border-focus
          width: 1.0,
        ),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(
          color: AppColors.error,
          width: 1.0,
        ),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(
          color: AppColors.error,
          width: 1.5,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── CREATE ACCOUNT BUTTON WIDGET ─────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _CreateAccountButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _CreateAccountButton({required this.onPressed});

  @override
  State<_CreateAccountButton> createState() => _CreateAccountButtonState();
}

class _CreateAccountButtonState extends State<_CreateAccountButton> {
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
          height: 64, // h-16
          decoration: const BoxDecoration(
            color: AppColors.goldLight,
            borderRadius: BorderRadius.zero, // Sharp corners
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'CREATE ACCOUNT',
                style: GoogleFonts.jost(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.backgroundDark,
                  letterSpacing: 2.8,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.backgroundDark,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
