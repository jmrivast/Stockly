import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../services/auth_error_message.dart';
import '../services/auth_service.dart';
import 'shared.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.authService});

  final AuthService authService;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  bool _hidden = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_loading || !_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await widget.authService.register(_email.text, _password.text);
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
              onPressed: _loading ? null : () => Navigator.pop(context),
              icon: const Icon(Icons.chevron_left),
              label: text('Stockly', size: 22, weight: FontWeight.w700),
            ),
          ),
          const StocklyMark(size: 56, alignment: Alignment.center),
          text('Crear cuenta', size: 28, weight: FontWeight.w700),
          text(
            'Comienza a organizar el inventario de tu negocio.',
            color: appMuted(context),
          ),
          text(
            'Correo electrónico',
            align: TextAlign.left,
            size: 13,
            weight: FontWeight.w500,
          ),
          TextFormField(
            key: const Key('register-email'),
            controller: _email,
            autocorrect: false,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(hintText: 'correo@ejemplo.com'),
            validator: (value) =>
                RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                    .hasMatch(value?.trim() ?? '')
                ? null
                : 'Introduce un correo válido.',
          ),
          text(
            'Contraseña',
            align: TextAlign.left,
            size: 13,
            weight: FontWeight.w500,
          ),
          TextFormField(
            key: const Key('register-password'),
            controller: _password,
            obscureText: _hidden,
            enableSuggestions: false,
            autocorrect: false,
            decoration: InputDecoration(
              hintText: 'Mínimo 6 caracteres',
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
                (value ?? '').length < 6 ? 'Usa al menos 6 caracteres.' : null,
          ),
          text(
            'Confirmar contraseña',
            align: TextAlign.left,
            size: 13,
            weight: FontWeight.w500,
          ),
          TextFormField(
            key: const Key('register-confirm'),
            controller: _confirm,
            obscureText: _hidden,
            enableSuggestions: false,
            autocorrect: false,
            decoration: const InputDecoration(hintText: 'Repite tu contraseña'),
            validator: (value) => value == _password.text
                ? null
                : 'Las contraseñas no coinciden.',
          ),
          FilledButton(
            onPressed: _loading ? null : _register,
            child: Text(_loading ? 'Registrando…' : 'Registrarse'),
          ),
          TextButton(
            onPressed: _loading ? null : () => Navigator.pop(context),
            child: const Text('¿Ya tienes cuenta? Inicia sesión'),
          ),
        ],
      ),
    ),
  );
}
