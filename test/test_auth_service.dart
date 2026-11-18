import 'dart:async';

import 'package:stockly_v2/services/auth_service.dart';

/// Autenticación local exclusiva de pruebas; no utiliza Firebase ni la red.
class TestAuthService implements AuthService {
  final _changes = StreamController<bool>.broadcast();
  bool _signedIn = false;
  Object? signInError;
  Object? resetError;
  String? lastEmail;
  String? lastPassword;
  String? lastResetEmail;

  @override
  bool get isSignedIn => _signedIn;

  @override
  String? get userId => _signedIn ? "test-user" : null;

  @override
  Stream<bool> get authStateChanges => _changes.stream;

  @override
  Future<void> signIn(String email, String password) async {
    lastEmail = email;
    lastPassword = password;
    final error = signInError;
    if (error != null) throw error;
    _setSignedIn(true);
  }

  @override
  Future<void> register(String email, String password) async {
    lastEmail = email;
    lastPassword = password;
    _setSignedIn(true);
  }

  @override
  Future<void> resetPassword(String email) async {
    lastResetEmail = email;
    final error = resetError;
    if (error != null) throw error;
  }

  @override
  Future<void> signOut() async => _setSignedIn(false);

  void _setSignedIn(bool value) {
    _signedIn = value;
    _changes.add(value);
  }

  Future<void> dispose() => _changes.close();
}
