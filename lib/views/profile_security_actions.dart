import 'package:flutter/material.dart';

import '../services/auth_error_message.dart';
import '../services/auth_service.dart';

class ProfileSecurityActions extends StatelessWidget {
  const ProfileSecurityActions({
    super.key,
    required this.auth,
    this.enabled = true,
  });

  final AuthService auth;
  final bool enabled;

  void _message(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _changeEmail(BuildContext context) async {
    var newEmail = '';
    final email = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cambiar correo'),
        content: TextField(
          key: const Key('new-email'),
          keyboardType: TextInputType.emailAddress,
          onChanged: (value) => newEmail = value,
          decoration: const InputDecoration(labelText: 'Nuevo correo'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, newEmail),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    if (!context.mounted || email == null) {
      return;
    }
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email.trim())) {
      _message(context, 'Introduce un correo válido.');
      return;
    }
    try {
      await auth.requestEmailChange(email);
      if (context.mounted) {
        _message(context, 'Revisa tu correo nuevo para confirmar el cambio.');
      }
    } catch (error) {
      if (context.mounted) {
        _message(context, authErrorMessage(error));
      }
    }
  }

  Future<void> _changePassword(BuildContext context) async {
    final email = auth.userEmail;
    if (email == null) {
      _message(context, 'No hay un correo asociado a la cuenta.');
      return;
    }
    try {
      await auth.resetPassword(email);
      if (context.mounted) {
        _message(context, 'Revisa tu correo para cambiar la contraseña.');
      }
    } catch (error) {
      if (context.mounted) {
        _message(context, authErrorMessage(error));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ListTile(
        leading: const Icon(Icons.mail_outline),
        title: Text(auth.userEmail ?? 'Sin correo'),
        subtitle: const Text('Correo de acceso'),
        trailing: TextButton(
          onPressed: enabled ? () => _changeEmail(context) : null,
          child: const Text('Cambiar'),
        ),
      ),
      TextButton.icon(
        onPressed: enabled ? () => _changePassword(context) : null,
        icon: const Icon(Icons.lock_reset_outlined),
        label: const Text('Cambiar contraseña por correo'),
      ),
    ],
  );
}
