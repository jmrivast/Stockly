import 'package:firebase_auth/firebase_auth.dart';

String authErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'Este correo ya está registrado.';
      case 'weak-password':
        return 'La contraseña es demasiado débil.';
      case 'invalid-email':
        return 'Introduce un correo válido.';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Correo o contraseña incorrectos.';
      case 'requires-recent-login':
        return 'Por seguridad, cierra sesión y vuelve a ingresar para cambiar el correo.';
      case 'network-request-failed':
        return 'No hay conexión a internet. Inténtalo nuevamente.';
      case 'too-many-requests':
        return 'Demasiados intentos. Prueba más tarde.';
      case 'operation-not-allowed':
        return 'Activa Email/Password en Firebase Authentication.';
    }
  }
  return 'No se pudo completar la operación. Inténtalo nuevamente.';
}
