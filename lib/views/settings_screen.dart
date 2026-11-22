import 'package:flutter/material.dart';

import '../models/app_appearance.dart';
import '../models/business_profile.dart';
import '../repositories/product_repository.dart';
import '../repositories/settings_repository.dart';
import '../services/auth_error_message.dart';
import '../services/auth_service.dart';
import 'about_stockly_screen.dart';
import 'categories_screen.dart';
import 'profile_screen.dart';
import 'settings_preferences.dart';
import 'settings_profile_tile.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.auth,
    required this.products,
    required this.settings,
    required this.appearance,
    required this.onAppearanceChanged,
  });

  final AuthService auth;
  final ProductRepository products;
  final SettingsRepository settings;
  final AppAppearance appearance;
  final Future<void> Function(AppAppearance) onAppearanceChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Future<BusinessProfile> _profile;
  AppAppearance? _localAppearance;

  @override
  void initState() {
    super.initState();
    _profile = _readProfile();
  }

  Future<BusinessProfile> _readProfile() async {
    try {
      return await widget.settings.loadProfile(widget.auth.userId!);
    } catch (_) {
      return const BusinessProfile();
    }
  }

  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            ProfileScreen(auth: widget.auth, settings: widget.settings),
      ),
    );
    if (mounted) {
      setState(() => _profile = _readProfile());
    }
  }

  Future<void> _updateAppearance(AppAppearance value) async {
    try {
      await widget.onAppearanceChanged(value);
      if (mounted) {
        setState(() => _localAppearance = value);
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se guardaron las preferencias.')),
      );
    }
  }

  Future<void> _signOut() async {
    try {
      await widget.auth.signOut();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(authErrorMessage(error))));
    }
  }

  Widget _link(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback tap,
  ) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: Text(subtitle),
    trailing: const Icon(Icons.chevron_right),
    onTap: tap,
  );

  @override
  Widget build(BuildContext context) {
    final appearance = _localAppearance ?? widget.appearance;
    final english = appearance.languageCode == 'en';
    return Scaffold(
      appBar: AppBar(title: Text(english ? 'Settings' : 'Configuración')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SettingsProfileTile(
            profile: _profile,
            auth: widget.auth,
            english: english,
            onTap: _openProfile,
          ),
          const Divider(),
          _link(
            Icons.category_outlined,
            english ? 'Manage categories' : 'Gestionar categorías',
            english
                ? 'Create and delete categories'
                : 'Crear y eliminar categorías',
            () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => CategoriesScreen(repository: widget.products),
              ),
            ),
          ),
          _link(
            Icons.inventory_2_outlined,
            english ? 'Manage products' : 'Administrar productos',
            english ? 'Open inventory' : 'Abrir inventario',
            () => Navigator.pushNamed(context, '/products'),
          ),
          _link(
            Icons.receipt_long_outlined,
            english ? 'Sales history' : 'Historial de ventas',
            english ? 'Sales and quantities' : 'Ventas y cantidades',
            () => Navigator.pushNamed(context, '/sales'),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: SettingsPreferences(
              value: appearance,
              onChanged: _updateAppearance,
            ),
          ),
          const Divider(),
          _link(
            Icons.info_outline,
            english ? 'About Stockly' : 'Acerca de Stockly',
            english ? 'About this app' : 'Información de la aplicación',
            () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const AboutStocklyScreen(),
              ),
            ),
          ),
          TextButton.icon(
            key: const Key('settings-sign-out'),
            onPressed: _signOut,
            icon: const Icon(Icons.logout_outlined),
            label: Text(english ? 'Sign out' : 'Cerrar sesión'),
          ),
        ],
      ),
    );
  }
}
