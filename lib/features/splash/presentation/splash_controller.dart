import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/splash_state.dart';
import '../../../core/theme/app_animations.dart';

/// SplashController — manages splash lifecycle timing.
///
/// Keeps all timing logic out of the widget. The page simply watches
/// state and reacts — it never controls its own lifecycle.
///
/// Timeline:
///   0ms      → animations begin (driven by SplashPage controllers)
///   2800ms   → status: holding
///   3200ms   → status: complete → page listener navigates to home
///
/// ISSUE-01 FIX — Cancellation safety:
///   Riverpod's [Ref] exposes [onDispose] which fires when the provider
///   is torn down (hot restart, test teardown, widget disposal). We register
///   a cancellation flag via [onDispose] so that any pending [Future.delayed]
///   callbacks do NOT mutate state after the provider is gone.
///   This prevents the [StateError] that occurs when setting state on a
///   disposed notifier.

class SplashController extends Notifier<SplashState> {
  /// Set to true by [ref.onDispose] — guards all post-await state writes.
  bool _disposed = false;

  @override
  SplashState build() {
    // Register the cancellation flag before starting any async work.
    ref.onDispose(() => _disposed = true);
    _startLifecycle();
    return const SplashState();
  }

  Future<void> _startLifecycle() async {
    // Wait for all splash animations to finish.
    await Future.delayed(AppAnimations.splashTotal);

    // Guard: provider may have been disposed during the delay.
    if (_disposed) return;
    state = state.copyWith(status: SplashStatus.holding);

    // Brief hold before signalling navigation readiness.
    await Future.delayed(AppAnimations.splashTaglineDelay + AppAnimations.fast);

    // Guard again: a second disposal window exists here.
    if (_disposed) return;
    state = state.copyWith(status: SplashStatus.complete);
  }
}

/// Provider — accessed by [SplashPage] to listen for navigation trigger.
final splashControllerProvider =
    NotifierProvider<SplashController, SplashState>(SplashController.new);
