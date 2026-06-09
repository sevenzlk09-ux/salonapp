import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/app_state_providers.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_radius.dart';

/// OnboardingPage — Wraps all three onboarding steps in a PageView
///
/// Enables swiping or clicking "Next" to transition between the screens.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        ref.watch(themeModeProvider);
        return Scaffold(
          backgroundColor: AppColors.backgroundDark,
          body: PageView(
            controller: _pageController,
            physics: const ClampingScrollPhysics(), // Clean, solid swipe boundary
            children: [
              _OnboardingStep1(pageController: _pageController),
              _OnboardingStep2(pageController: _pageController),
              _OnboardingStep3(pageController: _pageController),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── STEP 1 WIDGET ────────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _OnboardingStep1 extends StatefulWidget {
  final PageController pageController;

  const _OnboardingStep1({required this.pageController});

  @override
  State<_OnboardingStep1> createState() => _OnboardingStep1State();
}

class _OnboardingStep1State extends State<_OnboardingStep1>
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
      begin: const Offset(0.0, 0.05),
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

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background Image
        Positioned.fill(
          child: Image.network(
            'https://lh3.googleusercontent.com/aida-public/AB6AXuCKHFwjivaehfTgI2jtd6pI9zwBLoR1bllHzsO93D8Z8pfl5ogFg2738JD9QtIGIQzCfehm_DktL2IOjnfAlkCflb_htJl9Hlkq3wwDeERsm_x3ukK3EgGMAf6oF4ve5Yb3lIplddVZeaGgaOHil_GeHCKOJNRJNhp93PEu_ex0d5q5c0oT2Wc7UQ390oCOimFP3CI4RSaeBEWPTmXDuNZVl91oLTzZhxr1iW-ZdiclYcuc2FR2MyLEgC4Kr0_Zc3BmCQrUl8p127LK',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                Container(color: AppColors.backgroundBase),
            color: AppColors.isDarkMode
                ? Colors.black.withValues(alpha: 0.15)
                : Colors.white.withValues(alpha: 0.20),
            colorBlendMode: AppColors.isDarkMode ? BlendMode.saturation : BlendMode.lighten,
          ),
        ),

        // Theme-aware gradient overlay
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
                        AppColors.backgroundDark.withValues(alpha: 0.95),
                        AppColors.backgroundDark,
                      ]
                    : [
                        const Color(0xFFFAF9F6).withValues(alpha: 0.0),
                        const Color(0xFFFAF9F6).withValues(alpha: 0.30),
                        const Color(0xFFFAF9F6).withValues(alpha: 0.80),
                        AppColors.backgroundDark,
                      ],
                stops: const [0.0, 0.40, 0.85, 1.0],
              ),
            ),
          ),
        ),

        // Content
        SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Skip action
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPaddingH,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FadeTransition(
                      opacity: _fadeAnim,
                      child: TextButton(
                        onPressed: () => context.goNamed('login'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.white.withValues(alpha: 0.6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.sm,
                          ),
                        ),
                        child: Text(
                          'SKIP',
                          style: GoogleFonts.jost(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),

              // Text + Button details
              SlideTransition(
                position: _slideAnim,
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPaddingH,
                      vertical: AppSpacing.screenPaddingH,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'EST. 1994',
                          style: GoogleFonts.jost(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 4.2,
                            color: AppColors.goldLight,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 32,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                              height: 1.25,
                            ),
                            children: [
                              const TextSpan(text: 'Where Style Meets\n'),
                              TextSpan(
                                text: 'Craftsmanship',
                                style: GoogleFonts.playfairDisplay(
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Experience world-class grooming tailored for modern gentlemen who value excellence. Our master stylists blend timeless technique with contemporary vision.',
                          style: GoogleFonts.jost(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: AppColors.white.withValues(alpha: 0.8),
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.x3l),

                        _NextButton(
                          onPressed: () {
                            widget.pageController.nextPage(
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeInOutCubic,
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.xxl),

                        // Progress Dots Indicator (Dot 1 Active)
                        Row(
                          children: [
                            Container(
                              width: 24,
                              height: 4,
                              decoration: BoxDecoration(
                                color: AppColors.goldLight,
                                borderRadius: AppRadius.radiusFull,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Container(
                              width: 8,
                              height: 4,
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.2),
                                borderRadius: AppRadius.radiusFull,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Container(
                              width: 8,
                              height: 4,
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.2),
                                borderRadius: AppRadius.radiusFull,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── STEP 2 WIDGET ────────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _OnboardingStep2 extends StatefulWidget {
  final PageController pageController;

  const _OnboardingStep2({required this.pageController});

  @override
  State<_OnboardingStep2> createState() => _OnboardingStep2State();
}

class _OnboardingStep2State extends State<_OnboardingStep2>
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
      begin: const Offset(0.0, 0.05),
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

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;

    return Stack(
      children: [
        // Content Area Layout
        Positioned.fill(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Hero Image (Top 55% of height)
                SizedBox(
                  height: screenHeight * 0.55,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: const _ZoomingHeroImage(
                          imageUrl:
                              'https://lh3.googleusercontent.com/aida-public/AB6AXuBALfgxi-Ej8CEnU0mvZMJXBnIEUIxZC1Yz9BdpcjnczPq_EFXEH0TUTYT2Vw2vWKuH3_ojiMTut6Q8qDverRydnW_wODCsCypQGwUnsB3oWdGItc1YPfTC4BFk1rD7XM5512VsqvMwwSHb6pbbzxAM4wNR5J6m3pTLf-1e4LlxkQWBV-62qwRpRNptmtwWnoTcLACUmk95nM2pfBZpTPsGtl0UeZwQUtOhfg1Ny-3YAm3vYUgxoIHM-i1SiPne8ZYHytWoNIStjl3k',
                        ),
                      ),
                      // Theme-aware gradient bottom mask
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: AppColors.isDarkMode
                                  ? [
                                      Colors.transparent,
                                      Colors.transparent,
                                      AppColors.backgroundDark.withValues(alpha: 0.6),
                                      AppColors.backgroundDark,
                                    ]
                                  : [
                                      Colors.transparent,
                                      Colors.transparent,
                                      const Color(0xFFFAF9F6).withValues(alpha: 0.50),
                                      AppColors.backgroundDark,
                                    ],
                              stops: const [0.0, 0.45, 0.85, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Lower Info + Bento List Canvas (negative margin pull for alignment)
                Transform.translate(
                  offset: const Offset(0, -32),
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
                            // Headline
                            Text(
                              'Every Detail Matters',
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 30,
                                fontWeight: FontWeight.w600,
                                color: AppColors.white,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),

                            // Description
                            Text(
                              'From precision cuts to personalized care, every service is crafted to elevate your presence.',
                              style: GoogleFonts.jost(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: AppColors.white.withValues(alpha: 0.65),
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),

                            // Bento Style Glass Card Features
                            Column(
                              children: const [
                                _InteractiveGlassCard(
                                  icon: Icons.content_cut_rounded,
                                  label: 'Master Barbers',
                                ),
                                SizedBox(height: AppSpacing.md),
                                _InteractiveGlassCard(
                                  icon: Icons.auto_awesome_rounded,
                                  label: 'Premium Products',
                                ),
                                SizedBox(height: AppSpacing.md),
                                _InteractiveGlassCard(
                                  icon: Icons.diamond_rounded,
                                  label: 'Luxury Atmosphere',
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.x3l),

                            // Indicator (Dot 2 Active)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 8,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: AppColors.white.withValues(alpha: 0.2),
                                    borderRadius: AppRadius.radiusFull,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Container(
                                  width: 24,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: AppColors.goldLight,
                                    borderRadius: AppRadius.radiusFull,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Container(
                                  width: 8,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: AppColors.white.withValues(alpha: 0.2),
                                    borderRadius: AppRadius.radiusFull,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.lg),

                            // Action Button
                            _NextButton(
                              onPressed: () {
                                widget.pageController.nextPage(
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.easeInOutCubic,
                                );
                              },
                            ),
                            const SizedBox(height: AppSpacing.xl),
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

        // Overlay Header (Floating fixed at top)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPaddingH,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: Text(
                      'Elite Cuts',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.goldLight,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: TextButton(
                      onPressed: () => context.goNamed('login'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.white.withValues(alpha: 0.6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.sm,
                        ),
                      ),
                      child: Text(
                        'SKIP',
                        style: GoogleFonts.jost(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2.5,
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
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── STEP 3 WIDGET ────────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _OnboardingStep3 extends StatefulWidget {
  final PageController pageController;

  const _OnboardingStep3({required this.pageController});

  @override
  State<_OnboardingStep3> createState() => _OnboardingStep3State();
}

class _OnboardingStep3State extends State<_OnboardingStep3>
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
      begin: const Offset(0.0, 0.05),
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

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;

    return Stack(
      children: [
        // Content Area Layout
        Positioned.fill(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Hero Background Image (Top 65% of screen)
                SizedBox(
                  height: screenHeight * 0.60,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.network(
                          'https://lh3.googleusercontent.com/aida-public/AB6AXuAp1cYKkhA1Do6QSzO0MWRDDBO3rYp56G8OyEoPCXIvS-ZmCNxsvPmuwMQAZgbyDQdKwZ7B8aS-1HPKQOzg3qtiXnjC6vzzBCBjHiZSASrrhvhH0Gvyb-2or3laaYo8SDiGB_UMVbjPKoJedTxIm8PZdqHlHN1dASQ_roXKDtQkIuuJd9GDI5g-R1RQVJStXqso-1yj5vEkAiQGjwQl0OUa1cpGuPMNC2vyMnlgM0xV43N6RyvfkeFD-zBMaVPpKrWb2yiSsM2HxAaa',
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
                      // Theme-aware gradient bottom mask — luxury cream wash in light mode
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: AppColors.isDarkMode
                                  ? [
                                      AppColors.backgroundDark.withValues(alpha: 0.4),
                                      AppColors.backgroundDark.withValues(alpha: 0.95),
                                      AppColors.backgroundDark,
                                    ]
                                  : [
                                      const Color(0xFFFAF9F6).withValues(alpha: 0.20),
                                      const Color(0xFFFAF9F6).withValues(alpha: 0.70),
                                      AppColors.backgroundDark,
                                    ],
                              stops: const [0.0, 0.70, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Lower Info + Bento List Canvas (negative margin pull for alignment)
                Transform.translate(
                  offset: const Offset(0, -64),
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
                            // Progress bar indicators (w-8, w-8, w-12 equivalent)
                            Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: AppColors.goldLight.withValues(alpha: 0.2),
                                    borderRadius: AppRadius.radiusFull,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Container(
                                  width: 32,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: AppColors.goldLight.withValues(alpha: 0.2),
                                    borderRadius: AppRadius.radiusFull,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Container(
                                  width: 48,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: AppColors.goldLight,
                                    borderRadius: AppRadius.radiusFull,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.lg),

                            // Headline
                            Text(
                              'Reserve Your Signature Look',
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 28,
                                fontWeight: FontWeight.w600,
                                color: AppColors.white,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),

                            // Description
                            Text(
                              'Browse services, choose your preferred time, and enjoy a seamless luxury grooming experience.',
                              style: GoogleFonts.jost(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: AppColors.white.withValues(alpha: 0.65),
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),

                            // Bento-lite Features Layout
                            Column(
                              children: [
                                // Row 1: Full-width Item
                                const _BentoListTile(
                                  icon: Icons.event_available_rounded,
                                  label: 'Instant Booking',
                                ),
                                const SizedBox(height: AppSpacing.md),

                                // Row 2: 2 Columns
                                Row(
                                  children: const [
                                    Expanded(
                                      child: _BentoGridTile(
                                        icon: Icons.person_search_rounded,
                                        label: 'Personalized Service',
                                      ),
                                    ),
                                    SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: _BentoGridTile(
                                        icon: Icons.diamond_rounded,
                                        label: 'Premium Experience',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xxl),

                            // Get Started Button
                            _GetStartedButton(
                              onPressed: () => context.goNamed('login'),
                            ),
                            const SizedBox(height: 72), // extra space for bottom navigation bar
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

        // Overlay Header (Floating fixed at top)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPaddingH,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: IconButton(
                      onPressed: () => context.goNamed('login'),
                      icon: Icon(
                        Icons.close_rounded,
                        color: AppColors.white.withValues(alpha: 0.6),
                        size: 24,
                      ),
                      style: IconButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(40, 40),
                      ),
                    ),
                  ),
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: Text(
                      'LUMIÈRE',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.goldLight,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 40), // Spacer for centering LUMIÈRE title
                ],
              ),
            ),
          ),
        ),

        // Bottom Navigation Bar (Fixed Overlay)
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPaddingH,
              AppSpacing.md,
              AppSpacing.screenPaddingH,
              AppSpacing.x3l,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  AppColors.backgroundDark,
                  AppColors.backgroundDark.withValues(alpha: 0.0),
                ],
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Back Button (Left)
                GestureDetector(
                  onTap: () {
                    widget.pageController.previousPage(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOutCubic,
                    );
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.goldLight.withValues(alpha: 0.3),
                        width: 1.0,
                      ),
                    ),
                    child: Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.goldLight,
                      size: 20,
                    ),
                  ),
                ),

                // Next Button (Right)
                GestureDetector(
                  onTap: () => context.goNamed('login'),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.goldLight,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.goldLight.withValues(alpha: 0.2),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.backgroundDark,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── ZOOMING HERO IMAGE WIDGET ────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _ZoomingHeroImage extends StatefulWidget {
  final String imageUrl;

  const _ZoomingHeroImage({required this.imageUrl});

  @override
  State<_ZoomingHeroImage> createState() => _ZoomingHeroImageState();
}

class _ZoomingHeroImageState extends State<_ZoomingHeroImage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _zoomController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _zoomController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(
        parent: _zoomController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _zoomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Image.network(
            widget.imageUrl,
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
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── INTERACTIVE GLASS CARD WIDGET ────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _InteractiveGlassCard extends StatefulWidget {
  final IconData icon;
  final String label;

  const _InteractiveGlassCard({required this.icon, required this.label});

  @override
  State<_InteractiveGlassCard> createState() => _InteractiveGlassCardState();
}

class _InteractiveGlassCardState extends State<_InteractiveGlassCard> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.96),
      onTapUp: (_) => setState(() => _scale = 1.0),
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 150),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.backgroundCard.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.goldLight.withValues(alpha: 0.1),
                  width: 1.0,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.goldLight.withValues(alpha: 0.1),
                      border: Border.all(
                        color: AppColors.goldLight.withValues(alpha: 0.2),
                        width: 1.0,
                      ),
                    ),
                    child: Icon(
                      widget.icon,
                      color: AppColors.goldLight,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      widget.label.toUpperCase(),
                      style: GoogleFonts.jost(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2.0,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── BENTO LIST TILE WIDGET (Step 3 Full-width tile) ──────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _BentoListTile extends StatefulWidget {
  final IconData icon;
  final String label;

  const _BentoListTile({required this.icon, required this.label});

  @override
  State<_BentoListTile> createState() => _BentoListTileState();
}

class _BentoListTileState extends State<_BentoListTile> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.97),
      onTapUp: (_) => setState(() => _scale = 1.0),
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 150),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.backgroundCard, // bg-surface-container-low
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.goldLight.withValues(alpha: 0.2), // luxury-border
              width: 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.goldLight.withValues(alpha: 0.1),
                ),
                child: Icon(
                  widget.icon,
                  color: AppColors.goldLight,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  widget.label,
                  style: GoogleFonts.jost(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.0,
                    color: AppColors.white,
                  ),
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
// ── BENTO GRID TILE WIDGET (Step 3 Half-width tile) ──────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _BentoGridTile extends StatefulWidget {
  final IconData icon;
  final String label;

  const _BentoGridTile({required this.icon, required this.label});

  @override
  State<_BentoGridTile> createState() => _BentoGridTileState();
}

class _BentoGridTileState extends State<_BentoGridTile> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.96),
      onTapUp: (_) => setState(() => _scale = 1.0),
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 150),
        child: Container(
          padding: const EdgeInsets.all(16),
          height: 110,
          decoration: BoxDecoration(
            color: AppColors.backgroundCard, // bg-surface-container-low
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.goldLight.withValues(alpha: 0.2), // luxury-border
              width: 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                widget.icon,
                color: AppColors.goldLight,
                size: 24,
              ),
              Text(
                widget.label,
                style: GoogleFonts.jost(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  color: AppColors.white,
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
// ── NEXT BUTTON WIDGET ───────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _NextButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _NextButton({required this.onPressed});

  @override
  State<_NextButton> createState() => _NextButtonState();
}

class _NextButtonState extends State<_NextButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.96),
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
            color: AppColors.goldLight,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.goldLight.withValues(alpha: 0.15),
                blurRadius: 24,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Next',
                style: GoogleFonts.jost(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.backgroundDark,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.backgroundDark,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── GET STARTED BUTTON WIDGET (Step 3 final action) ──────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _GetStartedButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _GetStartedButton({required this.onPressed});

  @override
  State<_GetStartedButton> createState() => _GetStartedButtonState();
}

class _GetStartedButtonState extends State<_GetStartedButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.96),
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
            color: AppColors.goldLight,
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
            child: Text(
              'GET STARTED',
              style: GoogleFonts.jost(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.backgroundDark,
                letterSpacing: 2.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
