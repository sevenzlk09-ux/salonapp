/// SplashState — domain layer
///
/// Pure data, no Flutter imports. Describes every possible state the
/// splash screen can be in during its lifecycle.

library;

enum SplashStatus {
  /// Animations are running — screen is visible
  animating,

  /// All animations complete, holding before navigation
  holding,

  /// Ready to navigate — router should redirect
  complete,
}

class SplashState {
  final SplashStatus status;

  const SplashState({this.status = SplashStatus.animating});

  SplashState copyWith({SplashStatus? status}) {
    return SplashState(status: status ?? this.status);
  }

  bool get isComplete => status == SplashStatus.complete;
}
