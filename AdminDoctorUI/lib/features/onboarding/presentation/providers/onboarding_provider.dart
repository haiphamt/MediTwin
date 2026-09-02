import 'package:flutter_riverpod/flutter_riverpod.dart';

class OnboardingState {
  final bool hasCompletedOnboarding;

  const OnboardingState({this.hasCompletedOnboarding = false});

  OnboardingState copyWith({bool? hasCompletedOnboarding}) {
    return OnboardingState(
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
    );
  }
}

class OnboardingNotifier extends Notifier<OnboardingState> {
  @override
  OnboardingState build() {
    return const OnboardingState(hasCompletedOnboarding: false);
  }

  void completeOnboarding() {
    state = state.copyWith(hasCompletedOnboarding: true);
  }

  void resetOnboarding() {
    state = state.copyWith(hasCompletedOnboarding: false);
  }
}

final onboardingProvider =
    NotifierProvider<OnboardingNotifier, OnboardingState>(
      OnboardingNotifier.new,
    );
