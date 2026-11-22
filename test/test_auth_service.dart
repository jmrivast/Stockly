import 'dart:async';

import 'package:stockly_v2/services/auth_service.dart';

/// Autenticación simulada para pruebas, sin utilizar Firebase.
class TestAuthService implements AuthService {
  final _changes = StreamController<bool>.broadcast();

  bool _signedIn = false;
  Object? signInError;
  Object? resetError;

  String? lastEmail;
  String? lastPassword;
  String? lastResetEmail;
  String? requestedEmailChange;

  String? _userName;
  String? _userEmail;

  @override
  bool get isSignedIn => _signedIn;

  @override
  String? get userId => _signedIn ? 'test-user' : null;

  @override
  String? get userEmail => _userEmail;

  @override
  String? get userName => _userName;

  @override
  Stream<bool> get authStateChanges => _changes.stream;

  @override
  Future<void> signIn(String email, String password) async {
    lastEmail = email;
    lastPassword = password;
    _userEmail = email;

    final error = signInError;
    if (error != null) throw error;

    _setSignedIn(true);
  }

  @override
  Future<void> register(String email, String password) async {
    lastEmail = email;
    lastPassword = password;
    _userEmail = email;
    _setSignedIn(true);
  }

  @override
  Future<void> resetPassword(String email) async {
    lastResetEmail = email;
    final error = resetError;
    if (error != null) throw error;
  }

  @override
  Future<void> updateName(String name) async {
    _userName = name.trim();
  }

  @override
  Future<void> requestEmailChange(String email) async {
    requestedEmailChange = email.trim();
  }

  @override
  Future<void> signOut() async {
    _setSignedIn(false);
  }

  void _setSignedIn(bool value) {
    _signedIn = value;
    _changes.add(value);
  }

  Future<void> dispose() => _changes.close();
}
