import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._service);
  final AuthService _service;

  bool loading = false;
  String? error;
  UserProfile? me;

  /// Getter pour accéder à l'utilisateur actuel (alias de `me`).
  UserProfile? get currentUser => me;

  Future<void> login(String email, String password) async {
    loading = true;
    notifyListeners();
    try {
      me = await _service.login(email, password);
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> register(String email, String password) async {
    loading = true;
    notifyListeners();
    try {
      me = await _service.register(email, password);
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reset(String email) async {
    await _service.resetPassword(email);
  }

  Future<void> refreshProfile() async {
    try {
      me = await _service.me();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> logout() async {
    await _service.logout();
    me = null;
    notifyListeners();
  }
}

