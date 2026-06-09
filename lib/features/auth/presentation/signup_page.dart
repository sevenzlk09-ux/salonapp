import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rootx/features/auth/presentation/providers/auth_provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/providers/app_state_providers.dart';

/// SignupPage — Premium registration screen for Elite Cuts
class SignupPage extends ConsumerStatefulWidget {
  const SignupPage({super.key});

  @override
  ConsumerState<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends ConsumerState<SignupPage>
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
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'You must agree to the Terms & Conditions.',
            style: GoogleFonts.jost(
              color: AppColors.isDarkMode ? const Color(0xFFFFFFFF) : const Color(0xFF141414),
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: AppColors.backgroundCard,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: AppColors.goldLight.withValues(alpha: 0.5), width: 1.0),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      try {
        await ref.read(authRepositoryProvider).signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          fullName: _nameController.text.trim(),
          phoneNumber: _phoneController.text.trim(),
        );
        if (mounted) {
          context.goNamed('home');
        }
      } catch (e) {
        if (mounted) {
          String errorMessage = e.toString();
          if (errorMessage.contains('AuthException')) {
            errorMessage = errorMessage.replaceAll('AuthException: ', '');
          }

          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: AppColors.backgroundSheet,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: Text(
                'Registration Failed',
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
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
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
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your full name';
                                }
                                return null;
                              },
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
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your phone number';
                                }
                                return null;
                              },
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
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your password';
                                }
                                if (value.length < 8) {
                                  return 'Password must be at least 8 characters';
                                }
                                if (!RegExp(r'[A-Z]').hasMatch(value)) {
                                  return 'Must contain at least 1 capital letter';
                                }
                                if (!RegExp(r'[a-z]').hasMatch(value)) {
                                  return 'Must contain at least 1 small letter';
                                }
                                if (!RegExp(r'[0-9]').hasMatch(value)) {
                                  return 'Must contain at least 1 number';
                                }
                                if (!RegExp(r'[^a-zA-Z0-9]').hasMatch(value)) {
                                  return 'Must contain at least 1 special character';
                                }
                                return null;
                              },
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
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please confirm your password';
                                }
                                if (value != _passwordController.text) {
                                  return 'Passwords do not match';
                                }
                                return null;
                              },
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
                                    checkColor: const Color(0xFF0B0B0B),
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
                              isLoading: _isLoading,
                              onPressed: _handleSignup,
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
                              color: AppColors.isDarkMode
                                  ? const Color(0xFFFFFFFF).withValues(alpha: 0.6)
                                  : const Color(0xFF141414).withValues(alpha: 0.7),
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
      fillColor: AppColors.backgroundWarm,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero, // Sharp corners
        borderSide: BorderSide(
          color: AppColors.goldLight.withValues(alpha: 0.2), // gold-border
          width: 1.0,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(
          color: AppColors.goldLight, // gold-border-focus
          width: 1.0,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(
          color: AppColors.error,
          width: 1.0,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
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
  final bool isLoading;

  const _CreateAccountButton({required this.onPressed, this.isLoading = false});

  @override
  State<_CreateAccountButton> createState() => _CreateAccountButtonState();
}

class _CreateAccountButtonState extends State<_CreateAccountButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.isLoading ? null : (_) => setState(() => _scale = 0.98),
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
          height: 64, // h-16
          decoration: BoxDecoration(
            color: widget.isLoading ? AppColors.goldLight.withValues(alpha: 0.7) : AppColors.goldLight,
            borderRadius: BorderRadius.zero, // Sharp corners
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              widget.isLoading
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: const Color(0xFF0B0B0B),
                        strokeWidth: 2.5,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'CREATE ACCOUNT',
                          style: GoogleFonts.jost(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0B0B0B),
                            letterSpacing: 2.8,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: const Color(0xFF0B0B0B),
                          size: 20,
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
