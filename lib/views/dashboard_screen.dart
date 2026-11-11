import '../controllers/dashboard_controller.dart';
import 'product_detail_screen.dart';

import 'package:flutter/material.dart';

import '../config/app_config.dart';
import 'shared.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';
import '../data/app_repository.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.repository});
  final ProductRepository? repository;
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<List<Product>> _loading;
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _loading = (widget.repository ?? appProductRepository).getAll();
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
        body: PageBody(
          children: [
            text(
              'Stockly',
              size: 22,
              weight: FontWeight.w700,
              align: TextAlign.left,
            ),
            text('Panel general', size: 28, weight: FontWeight.w700),
            text('Resumen del inventario', color: muted),
            StockCard(
              color: soft,
              children: [
                text(
                  'Tu negocio, de un vistazo',
                  size: 18,
                  weight: FontWeight.w600,
                ),
              ],
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns =
                    constraints.maxWidth >= 300 &&
                        MediaQuery.textScalerOf(context).scale(14) <= 18.2
                    ? 2
                    : 1;
                return GridView.count(
                  key: const Key('dashboard-grid'),
                  crossAxisCount: columns,
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  children: [
                    _metric(
                      'Productos',
                      '${controller.totalProducts}',
                      'Productos registrados',
                    ),
                    _metric(
                      'Stock bajo',
                      '${controller.lowStockCount}',
                      'Productos por reponer',
                      warning,
                    ),
                    _metric(
                      'Unidades',
                      '${controller.totalUnits}',
                      'Disponibles',
                    ),
                    _metric(
                      'Categorías',
                      '${controller.categoryCount}',
                      'Categorías registradas',
                    ),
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
            text('Productos con stock bajo', size: 19, weight: FontWeight.w700),
            if (controller.lowStockProducts.isEmpty)
              text(
                'Todos los productos tienen existencias suficientes.',
                color: primary,
              ),
            for (final product in controller.lowStockProducts)
              StockCard(
                children: [
                  text(product.name, weight: FontWeight.w600),
                  text(
                    '${product.stock} unidades · Necesita reposición',
                    color: warning,
                  ),
                  TextButton.icon(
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
                    label: Text('Ver detalle de ${product.name}'),
                  ),
                ],
              ),
          ],
        ),
      );
    },
  );
  Widget _metric(
    String title,
    String value,
    String detail, [
    Color color = primary,
  ]) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        text(title, size: 13, weight: FontWeight.w500, color: muted),
        const SizedBox(height: 4),
        text(value, size: 25, weight: FontWeight.w700, color: color),
        const SizedBox(height: 4),
        text(detail, size: 11, color: muted),
      ],
    ),
  );
}
