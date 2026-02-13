import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingNotifier extends Notifier<bool> {
  static const String _keyOnboardingShown = 'onboarding_shown';

  @override
  bool build() {
    // Check if onboarding has been shown
    Future.microtask(() => _checkOnboardingStatus());
    return false; // Default: onboarding not shown
  }

  Future<void> _checkOnboardingStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hasShown = prefs.getBool(_keyOnboardingShown) ?? false;
      state = hasShown;
    } catch (e) {
      // Error loading - assume not shown
      state = false;
    }
  }

  Future<void> markOnboardingShown() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyOnboardingShown, true);
      state = true;
    } catch (e) {
      // Error saving - ignore
    }
  }

  bool get hasShownOnboarding => state;
}

final onboardingProvider = NotifierProvider<OnboardingNotifier, bool>(() {
  return OnboardingNotifier();
});
