import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/foundation.dart';

import '../models/auth_failure.dart';
import '../services/auth_service.dart';

/// Bridges the screens and [AuthService].
class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? service}) : _service = service ?? AuthService();

  final AuthService _service;
  bool _isLoading = false;

  bool get isLoading => _isLoading;
  User? get currentUser => _service.currentUser;
  Stream<User?> get authStateChanges => _service.authStateChanges;

  Future<void> login({required String email, required String password}) =>
      _run(() => _service.signIn(email: email, password: password));

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) =>
      _run(() => _service.register(name: name, email: email, password: password));

  Future<void> sendPasswordReset(String email) =>
      _run(() => _service.sendPasswordReset(email));

  Future<void> logout() async {
    await _run(_service.signOut);
    notifyListeners();
  }

  /// Toggles loading, runs [action], rethrows [AuthFailure] after reset.
  Future<void> _run(Future<void> Function() action) async {
    _isLoading = true;
    notifyListeners();
    try {
      await action();
    } on AuthFailure {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}