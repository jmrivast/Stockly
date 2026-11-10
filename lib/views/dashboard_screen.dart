import 'package:flutter/material.dart';

import '../config/app_config.dart';
import 'shared.dart';
import '../models/demo_product.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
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
                  '${demoProducts.length}',
                  'Productos de ejemplo',
                ),
                _metric(
                  'Stock bajo',
                  '${demoProducts.where((p) => p.lowStock).length}',
                  'Productos por reponer',
                  warning,
                ),
                _metric('Ventas', 'RD\$ 0', 'Importe acumulado de ejemplo'),
                _metric(
                  'Categorías',
                  '${demoProducts.map((p) => p.category).toSet().length}',
                  'Alimentos y bebidas',
                ),
              ],
            );
          },
        ),
        FilledButton(
          onPressed: () => Navigator.pushNamed(context, '/products'),
          child: const Text('Gestionar productos'),
        ),
      ],
    ),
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
