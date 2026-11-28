import 'package:flutter/material.dart';

import '../models/app_appearance.dart';

class SettingsPreferences extends StatelessWidget {
  const SettingsPreferences({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final AppAppearance value;
  final ValueChanged<AppAppearance> onChanged;

  @override
  Widget build(BuildContext context) {
    final english = value.languageCode == 'en';
    return Column(
      children: [
        DropdownButtonFormField<String>(
          key: const Key('settings-language'),
          initialValue: value.languageCode,
          decoration: InputDecoration(
            labelText: english ? 'Language' : 'Idioma',
            prefixIcon: const Icon(Icons.language_outlined),
          ),
          items: const [
            DropdownMenuItem(value: 'es', child: Text('Español')),
            DropdownMenuItem(value: 'en', child: Text('English')),
          ],
          onChanged: (choice) {
            if (choice != null) {
              onChanged(value.copyWith(languageCode: choice));
            }
          },
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 12),
          child: Text(
            english
                ? 'Language changes settings and system controls. Inventory and sales remain in Spanish.'
                : 'El idioma cambia la configuración y los controles del sistema. El inventario y las ventas permanecen en español.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        DropdownButtonFormField<ThemeMode>(
          key: const Key('settings-theme'),
          initialValue: value.themeMode,
          decoration: InputDecoration(
            labelText: english ? 'Appearance' : 'Apariencia',
            prefixIcon: const Icon(Icons.palette_outlined),
          ),
          items: [
            DropdownMenuItem(
              value: ThemeMode.system,
              child: Text(english ? 'System' : 'Sistema'),
            ),
            DropdownMenuItem(
              value: ThemeMode.light,
              child: Text(english ? 'Light' : 'Claro'),
            ),
            DropdownMenuItem(
              value: ThemeMode.dark,
              child: Text(english ? 'Dark' : 'Oscuro'),
            ),
          ],
          onChanged: (choice) {
            if (choice != null) {
              onChanged(value.copyWith(themeMode: choice));
            }
          },
        ),
      ],
    );
  }
}
