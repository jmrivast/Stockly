import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';

/// Evita acceder a las rutas de inventario sin una sesión activa.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.authService, required this.child});

  final AuthService authService;
  final Widget child;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Stream<bool> _changes;

  @override
  void initState() {
    super.initState();
    _changes = widget.authService.authStateChanges;
  }

  @override
  void didUpdateWidget(covariant AuthGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.authService != oldWidget.authService) {
      _changes = widget.authService.authStateChanges;
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<bool>(
    stream: _changes,
    initialData: widget.authService.isSignedIn,
    builder: (context, snapshot) => snapshot.data == true
        ? widget.child
        : LoginScreen(authService: widget.authService),
  );
}
