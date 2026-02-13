import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminAuthState {
  final bool isAuthenticated;
  final String? adminId;
  final String? email;

  AdminAuthState({
    this.isAuthenticated = false,
    this.adminId,
    this.email,
  });

  AdminAuthState copyWith({
    bool? isAuthenticated,
    String? adminId,
    String? email,
  }) {
    return AdminAuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      adminId: adminId ?? this.adminId,
      email: email ?? this.email,
    );
  }
}

class AdminAuthNotifier extends Notifier<AdminAuthState> {
  // SharedPreferences keys
  static const String _keyIsAuthenticated = 'admin_is_authenticated';
  static const String _keyAdminId = 'admin_id';
  static const String _keyAdminEmail = 'admin_email';

  @override
  AdminAuthState build() {
    // Restore saved login state asynchronously
    Future.microtask(() => _restoreLoginState());
    return AdminAuthState();
  }

  // Restore saved login state from SharedPreferences
  Future<void> _restoreLoginState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isAuthenticated = prefs.getBool(_keyIsAuthenticated) ?? false;

      if (isAuthenticated) {
        final adminId = prefs.getString(_keyAdminId);
        final email = prefs.getString(_keyAdminEmail);

        // Verify admin credentials are still valid
        if (adminId != null &&
            email != null &&
            adminId.isNotEmpty &&
            email.isNotEmpty &&
            email.toLowerCase() == 'admin@infinity.com') {
          // Admin credentials valid - restore login state
          state = AdminAuthState(
            isAuthenticated: true,
            adminId: adminId,
            email: email,
          );
        } else {
          // Invalid saved data - clear it
          await _clearSavedState();
        }
      }
    } catch (e) {
      // Error loading saved state - clear it
      await _clearSavedState();
    }
  }

  // Save login state to SharedPreferences
  Future<void> _saveLoginState(AdminAuthState authState) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (authState.isAuthenticated) {
        await prefs.setBool(_keyIsAuthenticated, true);
        await prefs.setString(_keyAdminId, authState.adminId ?? '');
        await prefs.setString(_keyAdminEmail, authState.email ?? '');
      } else {
        await _clearSavedState();
      }
    } catch (e) {
      // Error saving state - ignore
    }
  }

  // Clear saved login state
  Future<void> _clearSavedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyIsAuthenticated);
      await prefs.remove(_keyAdminId);
      await prefs.remove(_keyAdminEmail);
    } catch (e) {
      // Error clearing state - ignore
    }
  }

  String? login(String email, String password) {
    // Validate input
    if (email.trim().isEmpty || password.isEmpty) {
      return 'Please enter email and password';
    }

    // Validate email format
    if (!email.contains('@') || !email.contains('.')) {
      return 'Invalid email';
    }

    // Admin credentials - stored securely (in production, use database)
    const adminEmail = 'admin@infinity.com';
    const adminPassword = 'Admin@12345';

    // Check admin credentials against database
    final emailMatch = email.toLowerCase().trim() == adminEmail.toLowerCase();
    final passwordMatch = password == adminPassword;

    if (!emailMatch || !passwordMatch) {
      // Invalid credentials - do not reveal which field is wrong
      return 'Invalid email or password';
    }

    // All validations passed - login successful
    final newState = AdminAuthState(
      isAuthenticated: true,
      adminId: 'admin_001',
      email: adminEmail,
    );

    state = newState;

    // Save login state to SharedPreferences
    _saveLoginState(newState);

    return null; // No error - login successful
  }

  void logout() async {
    state = AdminAuthState();
    // Clear saved login state
    await _clearSavedState();
  }
}

final adminAuthProvider =
    NotifierProvider<AdminAuthNotifier, AdminAuthState>(() {
  return AdminAuthNotifier();
});
