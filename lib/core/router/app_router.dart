import 'package:go_router/go_router.dart';
import '../theme/app_animations.dart';
import '../../features/splash/presentation/splash_page.dart';
import '../../features/onboarding/presentation/onboarding_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/signup_page.dart';
import '../../features/auth/presentation/forgot_password_page.dart';
import '../../features/auth/presentation/forgot_password_success_page.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/services/presentation/service_details_page.dart';
import '../../features/bookings/presentation/booking_page.dart';
import '../../features/bookings/presentation/booking_success_page.dart';
import '../../features/contact/presentation/contact_page.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../features/services/domain/models/service_model.dart';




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

    // ── Home ─────────────────────────────────────────────────────────────────
    GoRoute(
      path: '/home',
      name: 'home',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const HomeScreen(),
        transitionsBuilder: AppAnimations.fadePageTransition,
        transitionDuration: AppAnimations.medium,
      ),
    ),

    // ── Service Details ──────────────────────────────────────────────────────
    GoRoute(
      path: '/service-details',
      name: 'service_details',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const ServiceDetailsPage(),
        transitionsBuilder: AppAnimations.fadePageTransition,
        transitionDuration: AppAnimations.medium,
      ),
    ),

    // ── Bookings ─────────────────────────────────────────────────────────────
    GoRoute(
      path: '/bookings',
      name: 'bookings',
      pageBuilder: (context, state) {
        final extra = state.extra as ServiceModel?;
        return CustomTransitionPage(
          key: state.pageKey,
          child: BookingPage(preSelectedService: extra),
          transitionsBuilder: AppAnimations.fadePageTransition,
          transitionDuration: AppAnimations.medium,
        );
      },
    ),

    // ── Booking Success ──────────────────────────────────────────────────────
    GoRoute(
      path: '/booking-success',
      name: 'booking_success',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, String>?;
        return CustomTransitionPage(
          key: state.pageKey,
          child: BookingSuccessPage(
            serviceName: extra?['serviceName'],
            dateTime: extra?['dateTime'],
            barberName: extra?['barberName'],
          ),
          transitionsBuilder: AppAnimations.fadePageTransition,
          transitionDuration: AppAnimations.medium,
        );
      },
    ),

    // ── Contact ───────────────────────────────────────────────────────────────
    GoRoute(
      path: '/contact',
      name: 'contact',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const ContactPage(),
        transitionsBuilder: AppAnimations.fadePageTransition,
        transitionDuration: AppAnimations.medium,
      ),
    ),

    // ── Settings ──────────────────────────────────────────────────────────────
    GoRoute(
      path: '/settings',
      name: 'settings',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const SettingsPage(),
        transitionsBuilder: AppAnimations.fadePageTransition,
        transitionDuration: AppAnimations.medium,
      ),
    ),
  ],
);


