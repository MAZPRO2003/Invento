import 'package:flutter_riverpod/flutter_riverpod.dart';

final authProvider = StateNotifierProvider<AuthNotifier, bool>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<bool> {
  AuthNotifier() : super(false);

  void login(String email, String password) {
    // Simple mock login for local implementation
    if (email.isNotEmpty && password.length >= 6) {
      state = true;
    }
  }

  void logout() {
    state = false;
  }
}
