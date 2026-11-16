import 'package:flutter/material.dart';

import '../config/app_config.dart';
import 'shared.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  bool _hidden = true;
  void _enter() => Navigator.pushNamedAndRemoveUntil(
    context,
    '/dashboard',
    (r) => r.isFirst,
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Form(
      key: _form,
      child: PageBody(
        children: [
          Align(
            alignment: Alignment.center,
            child: TextButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.chevron_left),
              label: text('Stockly', size: 22, weight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 12),
          const StocklyMark(size: 56, alignment: Alignment.center),
          text('Acceso al sistema', size: 28, weight: FontWeight.w700),
          text('Continúa para explorar tu inventario.', color: muted),
          const SizedBox(height: 8),
          text(
            'Correo electrónico',
            size: 13,
            weight: FontWeight.w500,
            align: TextAlign.left,
          ),
          TextFormField(
            key: const Key('email'),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            decoration: const InputDecoration(hintText: 'correo@ejemplo.com'),
            validator: (v) =>
                RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v?.trim() ?? '')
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
            validator: (v) => (v ?? '').isEmpty
                ? 'Introduce una contraseña para la demostración.'
                : null,
          ),
          FilledButton(
            onPressed: () {
              if (_form.currentState!.validate()) _enter();
            },
            child: const Text('Iniciar sesión'),
          ),
          text(
            'Prototipo académico. El acceso no valida\ncuentas ni almacena contraseñas.',
            size: 12,
            color: muted,
          ),
        ],
      ),
    ),
  );
}
