import '../controllers/dashboard_controller.dart';

import 'dart:async';

import '../repositories/firestore_product_repository.dart';
import '../services/auth_service.dart';
import '../services/auth_error_message.dart';
import 'product_detail_screen.dart';

import 'package:flutter/material.dart';

import '../config/app_config.dart';
import 'shared.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';
import '../data/app_repository.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.repository, this.authService});
  final ProductRepository? repository;
  final AuthService? authService;
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<List<Product>> _loading;
  StreamSubscription? _changes;
  @override
  void initState() {
    super.initState();
    _reload();
    if (widget.repository case final FirestoreProductRepository remote) {
      _changes = remote.products.snapshots().listen((_) {
        if (mounted) setState(_reload);
      });
    }
  }

  @override
  void dispose() {
    _changes?.cancel();
    super.dispose();
  }

  void _reload() {
    _loading = (widget.repository ?? appProductRepository).getAll();
  }

  Future<void> _signOut() async {
    try {
      await widget.authService!.signOut();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(authErrorMessage(error))));
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Product>>(
    future: _loading,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => setState(_reload),
              child: const Text('Error al cargar. Reintentar'),
            ),
          ),
        );
      }
      if (!snapshot.hasData) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final controller = DashboardController(products: snapshot.data!);
      return Scaffold(
        bottomNavigationBar: const StockNavigation(selected: 0),
        body: PageBody(
          maxWidth: 840,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: text(
                    'Stockly',
                    size: 22,
                    weight: FontWeight.w700,
                    align: TextAlign.left,
                  ),
                ),
                if (widget.authService != null)
                  IconButton(
                    key: const Key('sign-out'),
                    tooltip: 'Cerrar sesión',
                    icon: const Icon(Icons.logout_outlined),
                    onPressed: _signOut,
                  ),
                IconButton(
                  tooltip: 'Configuración',
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => Navigator.pushNamed(context, '/settings'),
                ),
              ],
            ),
            text('Panel general', size: 28, weight: FontWeight.w700),
            text('Resumen del inventario', color: appMuted(context)),
            text('Productos con stock bajo', size: 19, weight: FontWeight.w700),
            if (controller.lowStockProducts.isEmpty)
              text(
                controller.totalProducts == 0
                    ? 'Agrega tu primer producto para comenzar.'
                    : 'Todos los productos tienen existencias suficientes.',
                color: Theme.of(context).colorScheme.primary,
              ),
            for (final product in controller.lowStockProducts)
              StockCard(
                color: appWarningSurface(context),
                children: [
                  text(
                    product.name,
                    weight: FontWeight.w600,
                    align: TextAlign.left,
                  ),
                  text(
                    '${product.stockLabel} · Necesita reposición',
                    color: appWarning(context),
                    align: TextAlign.left,
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailScreen(
                              repository:
                                  widget.repository ?? appProductRepository,
                              productId: product.id!,
                            ),
                          ),
                        );
                        if (mounted) setState(_reload);
                      },
                      icon: const Icon(Icons.chevron_right),
                      label: const Text('Ver detalle'),
                    ),
                  ),
                ],
              ),
            LayoutBuilder(
              builder: (context, constraints) {
                final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
                final columns = constraints.maxWidth >= 640 && scale <= 1.4
                    ? 4
                    : constraints.maxWidth >= 260 && scale <= 1.6
                    ? 2
                    : 1;
                return GridView.count(
                  key: const Key('dashboard-grid'),
                  crossAxisCount: columns,
                  mainAxisExtent: 104 + (scale - 1) * 110,
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  children: [
                    _metric('Productos', '${controller.totalProducts}'),
                    _metric(
                      'Stock bajo',
                      '${controller.lowStockCount}',
                      appWarning(context),
                    ),
                    _metric('Unidades', '${controller.totalUnits}'),
                    _metric('Categorías', '${controller.categoryCount}'),
                  ],
                );
              },
            ),
            FilledButton(
              onPressed: () async {
                await Navigator.pushNamed(context, '/products');
                if (mounted) setState(_reload);
              },
              child: const Text('Gestionar productos'),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                await Navigator.pushNamed(context, '/sales');
                if (mounted) setState(_reload);
              },
              icon: const Icon(Icons.receipt_long_outlined),
              label: const Text('Registrar venta'),
            ),
          ],
        ),
      );
    },
  );
  Widget _metric(String title, String value, [Color? color]) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        text(
          title,
          size: 13,
          weight: FontWeight.w500,
          color: appMuted(context),
        ),
        const SizedBox(height: 4),
        text(
          value,
          size: 25,
          weight: FontWeight.w700,
          color: color ?? Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 4),
      ],
    ),
  );
}
