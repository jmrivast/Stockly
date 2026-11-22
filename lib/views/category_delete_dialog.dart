import 'package:flutter/material.dart';

/// Pide confirmación antes de eliminar una categoría del catálogo.
Future<bool> confirmCategoryDeletion(BuildContext context, String name) async {
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Eliminar categoría'),
          content: Text(
            '¿Eliminar "$name"? Si tiene productos asociados, '
            'primero deberás cambiar la categoría de esos productos.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Eliminar'),
            ),
          ],
        ),
      ) ??
      false;
}
