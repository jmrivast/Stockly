import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthService {
  bool get isSignedIn;
  String? get userId;
  String? get userEmail;
  String? get userName;
  Stream<bool> get authStateChanges;
  Future<void> signIn(String email, String password);
  Future<void> register(String email, String password);
  Future<void> resetPassword(String email);
  Future<void> signOut();
  Future<void> updateName(String name);
  Future<void> requestEmailChange(String email);
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  bool get isSignedIn => _auth.currentUser != null;

  @override
  String? get userId => _auth.currentUser?.uid;

  @override
  String? get userEmail => _auth.currentUser?.email;

  @override
  String? get userName => _auth.currentUser?.displayName;

  @override
  Stream<bool> get authStateChanges =>
      _auth.authStateChanges().map((user) => user != null);

  @override
  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  @override
  Future<void> register(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  @override
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  @override
  Future<void> updateName(String name) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Sesión no iniciada.');
    }
    await user.updateDisplayName(name.trim());
  }

  @override
  Future<void> requestEmailChange(String email) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Sesión no iniciada.');
    }
    await user.verifyBeforeUpdateEmail(email.trim());
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
