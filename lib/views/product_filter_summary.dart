import 'package:flutter/material.dart';

import '../config/app_config.dart';

class ProductFilterSummary extends StatelessWidget {
  final int visibleCount;
  final int lowStockCount;
  final bool hasActiveFilters;
  final VoidCallback onClear;

  const ProductFilterSummary({
    super.key,
    required this.visibleCount,
    required this.lowStockCount,
    required this.hasActiveFilters,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final singular = visibleCount == 1;

    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '$visibleCount producto${singular ? '' : 's'} '
          'encontrado${singular ? '' : 's'}'
          ' · $lowStockCount con stock bajo',
          key: const Key('products-summary'),
          style: const TextStyle(fontSize: 12, color: muted),
        ),
        if (hasActiveFilters)
          TextButton.icon(
            key: const Key('clear-product-filters'),
            onPressed: onClear,
            icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
            label: const Text('Limpiar filtros'),
          ),
      ],
    );
  }
}
