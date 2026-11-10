import 'package:flutter/material.dart';

import '../config/app_config.dart';
import 'shared.dart';
import '../models/demo_product.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _query = '', _category = 'Todos';
  @override
  Widget build(BuildContext context) {
    final products = demoProducts
        .where(
          (p) =>
              (_category == 'Todos' || p.category == _category) &&
              normalize('${p.name} ${p.category}').contains(normalize(_query)),
        )
        .toList();
    return Scaffold(
      bottomNavigationBar: const StockNavigation(selected: 1),
      body: PageBody(
        children: [
          Align(
            alignment: Alignment.center,
            child: TextButton.icon(
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacementNamed(context, '/dashboard');
                }
              },
              icon: const Icon(Icons.chevron_left),
              label: const Text('Panel general'),
            ),
          ),
          text('Productos', size: 28, weight: FontWeight.w700),
          text('Consulta y organiza tu inventario.', color: muted),
          text(
            'Buscar producto',
            size: 13,
            weight: FontWeight.w500,
            align: TextAlign.left,
          ),
          TextField(
            key: const Key('search'),
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              hintText: 'Buscar por nombre o categoría',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final c in ['Todos', 'Alimentos', 'Bebidas'])
                ChoiceChip(
                  label: Text(c),
                  selected: c == _category,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          text(
            '${products.length} productos de ejemplo',
            size: 12,
            color: muted,
          ),
          if (products.isEmpty)
            StockCard(
              children: [
                text(
                  'No encontramos productos',
                  size: 16,
                  weight: FontWeight.w600,
                ),
                text('Prueba con otro nombre o categoría.', color: muted),
              ],
            ),
          for (final p in products)
            StockCard(
              children: [
                text(p.name, size: 16, weight: FontWeight.w600),
                text(
                  '${p.category}  ·  RD\$ ${p.price.toStringAsFixed(2)}',
                  size: 12,
                  color: muted,
                ),
                text(
                  '${p.stock} unidades${p.lowStock ? ' · Stock bajo' : ''}',
                  size: 12,
                  weight: FontWeight.w500,
                  color: p.lowStock ? warning : primary,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
