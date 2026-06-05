import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_animations.dart';
import '../theme/app_colors.dart';
import '../../features/splash/presentation/splash_page.dart';
import '../../features/onboarding/presentation/onboarding_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/signup_page.dart';
import '../../features/auth/presentation/forgot_password_page.dart';
import '../../features/auth/presentation/forgot_password_success_page.dart';

/// AppRouter — Elite Cuts
///
/// Splash is the initial route. Every subsequent screen is added here
/// as it is built. All transitions use fade — consistent with the
/// luxury, deliberate brand feel.

final appRouter = GoRouter(
  debugLogDiagnostics: false,
  initialLocation: '/splash',
  routes: [
    // ── Splash ──────────────────────────────────────────────────────────────
    GoRoute(
      path: '/splash',
      name: 'splash',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const SplashPage(),
        transitionsBuilder: AppAnimations.fadePageTransition,
        transitionDuration: AppAnimations.medium,
      ),
    ),

    // ── Onboarding ──────────────────────────────────────────────────────────
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const OnboardingPage(),
        transitionsBuilder: AppAnimations.fadePageTransition,
        transitionDuration: AppAnimations.medium,
      ),
    ),

    // ── Login ───────────────────────────────────────────────────────────────
    GoRoute(
      path: '/login',
      name: 'login',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const LoginPage(),
        transitionsBuilder: AppAnimations.fadePageTransition,
        transitionDuration: AppAnimations.medium,
      ),
    ),

    // ── Signup ──────────────────────────────────────────────────────────────
    GoRoute(
      path: '/signup',
      name: 'signup',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const SignupPage(),
        transitionsBuilder: AppAnimations.fadePageTransition,
        transitionDuration: AppAnimations.medium,
      ),
    ),

    // ── Forgot Password ──────────────────────────────────────────────────────
    GoRoute(
      path: '/forgot-password',
      name: 'forgot_password',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const ForgotPasswordPage(),
        transitionsBuilder: AppAnimations.fadePageTransition,
        transitionDuration: AppAnimations.medium,
      ),
    ),

    // ── Forgot Password Success ──────────────────────────────────────────────
    GoRoute(
      path: '/forgot-password-success',
      name: 'forgot_password_success',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const ForgotPasswordSuccessPage(),
        transitionsBuilder: AppAnimations.fadePageTransition,
        transitionDuration: AppAnimations.medium,
      ),
    ),

    // ── Home (placeholder — replaced when Home screen is built) ─────────────
    GoRoute(
      path: '/home',
      name: 'home',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const _HomePlaceholder(),
        transitionsBuilder: AppAnimations.fadePageTransition,
        transitionDuration: AppAnimations.medium,
      ),
    ),

    // ── Future routes — add below as screens are built ───────────────────────
    // GoRoute(path: '/services',  name: 'services',  ...)
    // GoRoute(path: '/booking',   name: 'booking',   ...)
    // GoRoute(path: '/profile',   name: 'profile',   ...)
  ],
);

/// Temporary home placeholder — replaced when the Home screen is built.
// TODO: Remove when HomeScreen is implemented.
class _HomePlaceholder extends StatelessWidget {
  const _HomePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.splashBackground,
      body: Center(
        child: Text(
          'Home — Coming Soon',
          style: TextStyle(color: AppColors.goldLight),
        ),
      ),
    );
  }
}
