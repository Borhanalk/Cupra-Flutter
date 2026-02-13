import 'package:flutter_riverpod/flutter_riverpod.dart';

// Theme Provider - Dark theme is default
final themeModeProvider = NotifierProvider<ThemeModeNotifier, bool>(() {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends Notifier<bool> {
  @override
  bool build() {
    return true; // true = dark mode (default)
  }

  void toggleTheme() {
    state = !state;
  }

  void setDarkMode(bool isDark) {
    state = isDark;
  }
}
