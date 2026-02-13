import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthState {
  final bool isAuthenticated;
  final String? userId;
  final String? email;
  final String? role;

  AuthState({
    this.isAuthenticated = false,
    this.userId,
    this.email,
    this.role,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    String? userId,
    String? email,
    String? role,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      userId: userId ?? this.userId,
      email: email ?? this.email,
      role: role ?? this.role,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  // In-memory storage for registered users (in production, use database)
  final List<User> _registeredUsers = [];

  // SharedPreferences keys
  static const String _keyIsAuthenticated = 'user_is_authenticated';
  static const String _keyUserId = 'user_id';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserRole = 'user_role';

  @override
  AuthState build() {
    // Seed default admin user
    _seedDefaultUsers();
    // Restore saved login state asynchronously
    Future.microtask(() => _restoreLoginState());
    return AuthState();
  }

  // Restore saved login state from SharedPreferences
  Future<void> _restoreLoginState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isAuthenticated = prefs.getBool(_keyIsAuthenticated) ?? false;
      
      if (isAuthenticated) {
        final userId = prefs.getString(_keyUserId);
        final email = prefs.getString(_keyUserEmail);
        final role = prefs.getString(_keyUserRole);

        // Verify user still exists in database
        if (userId != null && email != null && userId.isNotEmpty && email.isNotEmpty) {
          final userIndex = _registeredUsers.indexWhere(
            (u) => u.id == userId && u.email.toLowerCase() == email.toLowerCase(),
          );

          if (userIndex != -1) {
            // User exists - restore login state
            state = AuthState(
              isAuthenticated: true,
              userId: userId,
              email: email,
              role: role ?? 'user',
            );
          } else {
            // User not found - clear saved state
            await _clearSavedState();
          }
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
  Future<void> _saveLoginState(AuthState authState) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (authState.isAuthenticated) {
        await prefs.setBool(_keyIsAuthenticated, true);
        await prefs.setString(_keyUserId, authState.userId ?? '');
        await prefs.setString(_keyUserEmail, authState.email ?? '');
        await prefs.setString(_keyUserRole, authState.role ?? 'user');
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
      await prefs.remove(_keyUserId);
      await prefs.remove(_keyUserEmail);
      await prefs.remove(_keyUserRole);
    } catch (e) {
      // Error clearing state - ignore
    }
  }

  void _seedDefaultUsers() {
    // Add default admin user if not exists
    if (_registeredUsers.isEmpty || 
        !_registeredUsers.any((u) => u.email == 'admin@infinity.com')) {
      _registeredUsers.add(User(
        id: 'admin_001',
        email: 'admin@infinity.com',
        password: 'Admin@12345',
        fullName: 'Admin User',
        role: 'admin',
        createdAt: DateTime.now(),
      ));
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

    // Find user by email in database (registered users list)
    final userIndex = _registeredUsers.indexWhere(
      (u) => u.email.toLowerCase().trim() == email.toLowerCase().trim(),
    );

    // Check if user exists in database
    if (userIndex == -1) {
      // User not found in database
      return 'Invalid email or password';
    }

    // Get user from database
    final user = _registeredUsers[userIndex];

    // Verify user exists and has valid ID
    if (user.id.isEmpty || user.email.isEmpty) {
      return 'System error. Please try again.';
    }

    // Check password - must match exactly
    if (user.password != password) {
      return 'Invalid email or password';
    }

    // All validations passed - login successful
    final newState = AuthState(
      isAuthenticated: true,
      userId: user.id,
      email: user.email,
      role: user.role,
    );
    
    state = newState;
    
    // Save login state to SharedPreferences
    _saveLoginState(newState);

    return null; // No error - login successful
  }

  String? register(String email, String password, String fullName) {
    // Validate input
    if (email.trim().isEmpty || password.isEmpty || fullName.trim().isEmpty) {
      return 'Please fill in all fields';
    }

    // Validate email format
    if (!email.contains('@') || !email.contains('.')) {
      return 'Invalid email';
    }

    // Validate password length
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }

    // Validate full name length
    if (fullName.trim().length < 2) {
      return 'Full name must be at least 2 characters';
    }

    // Check if email already exists in database
    final emailExists = _registeredUsers.any(
      (u) => u.email.toLowerCase().trim() == email.toLowerCase().trim(),
    );

    if (emailExists) {
      return 'This email is already registered';
    }

    // Create new user with unique ID
    final newUser = User(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      email: email.trim(),
      password: password, // In production, hash this password
      fullName: fullName.trim(),
      role: 'user',
      createdAt: DateTime.now(),
    );

    // Add user to database (registered users list)
    _registeredUsers.add(newUser);

    // Auto-login after successful registration
    final newState = AuthState(
      isAuthenticated: true,
      userId: newUser.id,
      email: newUser.email,
      role: newUser.role,
    );
    
    state = newState;
    
    // Save login state to SharedPreferences
    _saveLoginState(newState);

    return null; // No error - registration successful
  }

  void logout() async {
    state = AuthState();
    // Clear saved login state
    await _clearSavedState();
    // Note: Welcome will be reset when user logs in again
  }

  // Get current user from database
  User? getCurrentUser() {
    if (!state.isAuthenticated || state.userId == null || state.userId!.isEmpty) {
      return null;
    }

    // Find user in database
    final userIndex = _registeredUsers.indexWhere(
      (u) => u.id == state.userId,
    );

    if (userIndex == -1) {
      // User not found in database - logout for security
      logout();
      return null;
    }

    return _registeredUsers[userIndex];
  }

  // Get all registered users (for admin purposes)
  List<User> getAllUsers() {
    return List<User>.from(_registeredUsers);
  }

  // Check if user exists in database
  bool userExists(String email) {
    return _registeredUsers.any(
      (u) => u.email.toLowerCase().trim() == email.toLowerCase().trim(),
    );
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
