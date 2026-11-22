import 'package:flutter/material.dart';

import '../data/user_repository.dart';
import '../models/app_appearance.dart';
import '../repositories/product_repository.dart';
import '../repositories/sale_repository.dart';
import '../repositories/settings_repository.dart';
import '../services/auth_service.dart';
import 'dashboard_screen.dart';
import 'products_screen.dart';
import 'sales_screen.dart';
import 'settings_screen.dart';

/// Obtiene el repositorio de inventario correspondiente al usuario actual.
class UserInventory extends StatefulWidget {
  const UserInventory({
    super.key,
    required this.auth,
    required this.repository,
    required this.dashboard,
    required this.sales,
    required this.settingsPage,
    required this.settingsRepository,
    required this.appearance,
    required this.onAppearanceChanged,
  });
  final AuthService auth;
  final ProductRepository? repository;
  final bool dashboard;
  final bool sales;
  final bool settingsPage;
  final SettingsRepository settingsRepository;
  final AppAppearance appearance;
  final Future<void> Function(AppAppearance) onAppearanceChanged;
  @override
  State<UserInventory> createState() => _UserInventoryState();
}

class _UserInventoryState extends State<UserInventory> {
  String? _uid;
  Future<ProductRepository>? _loading;

  @override
  Widget build(BuildContext context) {
    final uid = widget.auth.userId;
    if (uid == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_uid != uid) {
      _uid = uid;
      _loading = widget.repository == null
          ? repositoryForUser(uid)
          : Future.value(widget.repository!);
    }
    return FutureBuilder<ProductRepository>(
      future: _loading,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () =>
                    setState(() => _loading = repositoryForUser(uid)),
                child: const Text('No se pudo abrir el inventario. Reintentar'),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (widget.settingsPage) {
          return SettingsScreen(
            auth: widget.auth,
            products: snapshot.data!,
            settings: widget.settingsRepository,
            appearance: widget.appearance,
            onAppearanceChanged: widget.onAppearanceChanged,
          );
        }
        if (widget.sales) {
          return SalesScreen(
            products: snapshot.data!,
            sales: saleRepositoryFor(snapshot.data!),
          );
        }
        return widget.dashboard
            ? DashboardScreen(
                repository: snapshot.data!,
                authService: widget.auth,
              )
            : ProductsScreen(repository: snapshot.data!);
      },
    );
  }
}
