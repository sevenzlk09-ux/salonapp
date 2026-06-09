import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rootx/features/auth/presentation/providers/auth_provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_animations.dart';
import 'splash_controller.dart';
import 'widgets/splash_decorative_line.dart';
import 'widgets/splash_logo.dart';
import 'widgets/splash_brand_text.dart';
import '../../../core/providers/app_state_providers.dart';

/// SplashPage — Elite Cuts
///
/// Orchestrates 5 independent [AnimationController]s:
///
///   1. [_lineController]      — decorative lines width expansion
///   2. [_logoController]      — logo fade + scale (0.95 → 1.0)
///   3. [_glowController]      — infinite breathing glow pulse
///   4. [_wordmarkController]  — "ELITE CUTS" reveal from bottom
///   5. [_taglineController]   — tagline delayed reveal
///
/// Stagger timeline (ms from page mount):
///   0ms    → lines expand
///   300ms  → logo fade-in + scale, glow loop starts
///   900ms  → wordmark reveals
///   1200ms → tagline reveals
///
/// Navigation:
///   [ref.listen] is called inside [build()] — the only valid location
///   for WidgetRef subscription in a ConsumerStatefulWidget.
///   Side-effects are deferred via [addPostFrameCallback] so navigation
///   never fires during a build cycle. [_hasNavigated] prevents duplicate
///   navigation on subsequent rebuilds.

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with TickerProviderStateMixin {
  // ── Animation controllers ─────────────────────────────────────────────────
  late final AnimationController _lineController;
  late final AnimationController _logoController;
  late final AnimationController _glowController;
  late final AnimationController _wordmarkController;
  late final AnimationController _taglineController;

  // ── Animations ────────────────────────────────────────────────────────────
  late final Animation<double> _lineAnim;
  late final Animation<double> _logoFadeAnim;
  late final Animation<double> _logoScaleAnim;
  late final Animation<double> _glowAnim;
  late final Animation<double> _wordmarkAnim;
  late final Animation<double> _taglineAnim;

  /// Prevents duplicate navigation on subsequent rebuilds.
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    _initControllers();
    _initAnimations();
    _startSequence();
  }

  void _initControllers() {
    _lineController = AnimationController(
      vsync: this,
      duration: AppAnimations.splashLineExpand,
    );
    _logoController = AnimationController(
      vsync: this,
      duration: AppAnimations.splashFadeIn,
    );
    _glowController = AnimationController(
      vsync: this,
      duration: AppAnimations.splashGlowPulse,
    );
    _wordmarkController = AnimationController(
      vsync: this,
      duration: AppAnimations.splashWordmarkReveal,
    );
    _taglineController = AnimationController(
      vsync: this,
      duration: AppAnimations.splashTaglineReveal,
    );
  }

  void _initAnimations() {
    _lineAnim = CurvedAnimation(
      parent: _lineController,
      curve: AppAnimations.smooth,
    );
    _logoFadeAnim = CurvedAnimation(
      parent: _logoController,
      curve: AppAnimations.entrance,
    );
    _logoScaleAnim = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: AppAnimations.entrance),
    );
    _glowAnim = CurvedAnimation(
      parent: _glowController,
      curve: AppAnimations.smooth,
    );
    _wordmarkAnim = CurvedAnimation(
      parent: _wordmarkController,
      curve: AppAnimations.entrance,
    );
    _taglineAnim = CurvedAnimation(
      parent: _taglineController,
      curve: AppAnimations.entrance,
    );
  }

  Future<void> _startSequence() async {
    if (!mounted) return;
    _lineController.forward();

    await Future.delayed(AppAnimations.splashLogoDelay);
    if (!mounted) return;
    _startGlowLoop();
    _logoController.forward();

    await Future.delayed(AppAnimations.splashWordmarkDelay);
    if (!mounted) return;
    _wordmarkController.forward();

    await Future.delayed(AppAnimations.splashTaglineDelay);
    if (!mounted) return;
    _taglineController.forward();
  }

  void _startGlowLoop() {
    _glowController.forward().then((_) {
      if (mounted) {
        _glowController.reverse().then((_) {
          if (mounted) _startGlowLoop();
        });
      }
    });
  }

  @override
  void dispose() {
    _lineController.dispose();
    _logoController.dispose();
    _glowController.dispose();
    _wordmarkController.dispose();
    _taglineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: isDark ? AppColors.splashBackground : AppColors.backgroundDark,
      systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    ));

    // ref.listen MUST live inside build() — hard Riverpod rule.
    // WidgetRef (ref) is only valid during the build phase.
    // addPostFrameCallback defers the actual navigation call so it
    // never executes mid-build. _hasNavigated guards against repeats.
    ref.listen(splashControllerProvider, (previous, next) {
      if (next.isComplete && !_hasNavigated) {
        _hasNavigated = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            final currentUser = ref.read(authRepositoryProvider).currentUser;
            if (currentUser != null) {
              context.goNamed('home');
            } else {
              context.goNamed('onboarding');
            }
          }
        });
      }
    });

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 0.65,
            colors: [
              AppColors.goldSubtle,
              AppColors.backgroundDark,
            ],
            stops: const [0.0, 1.0],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // ── Top decorative line ────────────────────────────────────
              Positioned(
                top: AppSpacing.screenPaddingV,
                left: 0,
                right: 0,
                child: Center(
                  child: SplashDecorativeLine(
                    widthAnimation: _lineAnim,
                    maxWidth: 48.0,
                  ),
                ),
              ),

              // ── Centre content ─────────────────────────────────────────
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      label: 'Elite Cuts logo',
                      child: SplashLogo(
                        fadeAnimation: _logoFadeAnim,
                        scaleAnimation: _logoScaleAnim,
                        glowAnimation: _glowAnim,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.splashLogoWordmarkGap),
                    Semantics(
                      liveRegion: true,
                      child: SplashBrandText(
                        wordmarkAnimation: _wordmarkAnim,
                        taglineAnimation: _taglineAnim,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Bottom decorative line ─────────────────────────────────
              Positioned(
                bottom: AppSpacing.screenPaddingV,
                left: 0,
                right: 0,
                child: Center(
                  child: SplashDecorativeLine(
                    widthAnimation: _lineAnim,
                    maxWidth: 48.0,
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
