import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../services/auth_error_message.dart';
import '../services/auth_service.dart';
import 'shared.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, required this.authService});

  final AuthService authService;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_loading || !_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await widget.authService.resetPassword(_email.text);
      if (mounted) setState(() => _sent = true);
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      // No revelamos si una cuenta existe o no.
      if (error.code == 'user-not-found') {
        setState(() => _sent = true);
      } else {
        _showError(error);
      }
    } catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(Object error) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(authErrorMessage(error))));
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
          text('Recuperar contraseña', size: 27, weight: FontWeight.w700),
          if (_sent) ...[
            Icon(
              Icons.mark_email_read_outlined,
              color: Theme.of(context).colorScheme.primary,
              size: 48,
            ),
            text(
              'Si existe una cuenta asociada a este correo, '
              'recibirás un enlace para restablecer tu contraseña.',
              color: appMuted(context),
            ),
            text(
              'Revisa también tu carpeta de spam.',
              color: appMuted(context),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Volver al inicio de sesión'),
            ),
          ] else ...[
            text(
              'Escribe el correo de tu cuenta y te enviaremos '
              'instrucciones para cambiar tu contraseña.',
              color: appMuted(context),
            ),
            text(
              'Correo electrónico',
              size: 13,
              weight: FontWeight.w500,
              align: TextAlign.left,
            ),
            TextFormField(
              key: const Key('reset-email'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              decoration: const InputDecoration(hintText: 'correo@ejemplo.com'),
              validator: (value) =>
                  RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                      .hasMatch(value?.trim() ?? '')
                  ? null
                  : 'Introduce un correo válido.',
            ),
            FilledButton(
              onPressed: _loading ? null : _send,
              child: Text(_loading ? 'Enviando…' : 'Enviar enlace'),
            ),
          ],
        ],
      ),
    ),
  );
}
