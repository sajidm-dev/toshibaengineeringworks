import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum AuthStatus { initializing, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final SupabaseClient _supabase;

  AuthProvider(this._supabase) {
    _init();
    _listenToAuthChanges();
  }

  AuthStatus _status = AuthStatus.initializing;
  String? _errorMessage;

  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;

  void _listenToAuthChanges() {
    _supabase.auth.onAuthStateChange.listen((data) {
      final session = data.session;
      _status = session != null
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
      debugPrint('[AuthProvider] Auth state changed: $_status');
      notifyListeners();
    });
  }

  Future<void> _init() async {
    final session = _supabase.auth.currentSession;
    _status = session != null
        ? AuthStatus.authenticated
        : AuthStatus.unauthenticated;
    debugPrint('[AuthProvider] Initialized: $_status');
    notifyListeners();
  }

  Future<bool> login({required String email, required String password}) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.session == null) {
        _errorMessage = 'Login failed';
        notifyListeners();
        return false;
      }

      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _supabase.auth.signOut();
    } finally {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
