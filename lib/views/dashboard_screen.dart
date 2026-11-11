
import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../controllers/dashboard_controller.dart';
import '../models/demo_product.dart';
import 'product_detail_screen.dart';
import 'shared.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  // Abrir los detalles del producto.
  void _openDetail(
    BuildContext context,
    DemoProduct product,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          name: product.name,
          category: product.category,
          price: product.price,
          stock: product.stock,
          minimum: product.minimum,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = DashboardController();

    return Scaffold(
      body: PageBody(
        children: [
          text(
            'Stockly',
            size: 22,
            weight: FontWeight.w700,
            align: TextAlign.left,
          ),

          text(
            'Panel general',
            size: 28,
            weight: FontWeight.w700,
          ),

          text(
            'Resumen del inventario',
            color: muted,
          ),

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
                  MediaQuery.textScalerOf(context)
                          .scale(14) <= 18.2
                      ? 2
                      : 1;

              return GridView.count(
                key: const Key('dashboard-grid'),
                crossAxisCount: columns,
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics:
                    const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  _metric(
                    'Productos',
                    '${controller.totalProducts}',
                    'Registrados',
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
                    'Tipos de productos',
                  ),
                ],
              );
            },
          ),

          FilledButton.icon(
            onPressed: () =>
                Navigator.pushNamed(context, '/products'),
            icon: const Icon(Icons.inventory_2_outlined),
            label: const Text('Gestionar productos'),
          ),

          text(
            'Productos con stock bajo',
            size: 19,
            weight: FontWeight.w700,
            align: TextAlign.left,
          ),

          if (controller.lowStockProducts.isEmpty)
            StockCard(
              children: [
                text(
                  'Todos los productos tienen '
                  'existencias suficientes.',
                  color: primary,
                ),
              ],
            ),

          for (final product
              in controller.lowStockProducts)
            InkWell(
              onTap: () => _openDetail(context, product),
              borderRadius: BorderRadius.circular(16),
              child: StockCard(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: warning,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${product.stock} unidades',
                              style: const TextStyle(
                                color: warning,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _metric(
    String title,
    String value,
    String detail, [
    Color color = primary,
  ]) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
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
            color: muted,
          ),
          const SizedBox(height: 4),
          text(
            value,
            size: 25,
            weight: FontWeight.w700,
            color: color,
          ),
          const SizedBox(height: 4),
          text(
            detail,
            size: 11,
            color: muted,
          ),
        ],
      ),
    );
  }
}
