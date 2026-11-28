import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../services/auth_error_message.dart';
import '../services/auth_service.dart';
import 'shared.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.authService});

  final AuthService authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _enter() async {
    if (_loading || !_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await widget.authService.signIn(_email.text, _password.text);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (_) => false);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(authErrorMessage(error))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Form(
      key: _form,
      child: PageBody(
        children: [
          Align(
            alignment: Alignment.center,
            child: TextButton.icon(
              onPressed: _loading
                  ? null
                  : () {
                      final navigator = Navigator.of(context);
                      if (navigator.canPop()) {
                        navigator.pop();
                      } else {
                        navigator.pushNamedAndRemoveUntil('/', (_) => false);
                      }
                    },
              icon: const Icon(Icons.chevron_left),
              label: text('Stockly', size: 22, weight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 12),
          const StocklyMark(size: 56, alignment: Alignment.center),
          text('Acceso al sistema', size: 28, weight: FontWeight.w700),
          text(
            'Continúa para explorar tu inventario.',
            color: appMuted(context),
          ),
          const SizedBox(height: 8),
          text(
            'Correo electrónico',
            size: 13,
            weight: FontWeight.w500,
            align: TextAlign.left,
          ),
          TextFormField(
            key: const Key('email'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            decoration: const InputDecoration(hintText: 'correo@ejemplo.com'),
            validator: (value) =>
                RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                    .hasMatch(value?.trim() ?? '')
                ? null
                : 'Introduce un correo válido.',
          ),
          text(
            'Contraseña',
            size: 13,
            weight: FontWeight.w500,
            align: TextAlign.left,
          ),
          TextFormField(
            key: const Key('password'),
            controller: _password,
            obscureText: _hidden,
            enableSuggestions: false,
            autocorrect: false,
            decoration: InputDecoration(
              hintText: 'Introduce tu contraseña',
              suffixIcon: IconButton(
                tooltip: _hidden ? 'Mostrar contraseña' : 'Ocultar contraseña',
                onPressed: () => setState(() => _hidden = !_hidden),
                icon: Icon(
                  _hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) =>
                (value ?? '').isEmpty ? 'Introduce tu contraseña.' : null,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _loading
                  ? null
                  : () => Navigator.pushNamed(context, '/forgot-password'),
              child: const Text('¿Olvidaste tu contraseña?'),
            ),
          ),
          FilledButton(
            onPressed: _loading ? null : _enter,
            child: _loading
                ? const Text('Ingresando…')
                : const Text('Iniciar sesión'),
          ),
          TextButton(
            onPressed: _loading
                ? null
                : () => Navigator.pushNamed(context, '/register'),
            child: const Text('¿No tienes cuenta? Regístrate'),
          ),
        ],
      ),
    ),
  );
}
