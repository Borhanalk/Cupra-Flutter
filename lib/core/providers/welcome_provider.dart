import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider to track if welcome message has been shown
final welcomeShownProvider = NotifierProvider<WelcomeNotifier, bool>(() {
  return WelcomeNotifier();
});

class WelcomeNotifier extends Notifier<bool> {
  @override
  bool build() {
    return false;
  }

  void markShown() {
    state = true;
  }

  void reset() {
    state = false;
  }
}

/// Mark welcome as shown
void markWelcomeShown(WidgetRef ref) {
  ref.read(welcomeShownProvider.notifier).markShown();
}

/// Reset welcome (useful for logout)
void resetWelcome(WidgetRef ref) {
  ref.read(welcomeShownProvider.notifier).reset();
}
