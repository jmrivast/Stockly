
import 'package:flutter/material.dart';

import '../config/app_config.dart';
import 'shared.dart';

class ProductDetailScreen extends StatelessWidget {
  final String name;
  final String category;
  final double price;
  final int stock;
  final int minimum;

  const ProductDetailScreen({
    super.key,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    required this.minimum,
  });

  bool get lowStock => stock <= minimum;

  Widget _infoRow(
    IconData icon,
    String label,
    String value, {
    Color color = dark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: muted,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de producto'),
        backgroundColor: background,
      ),
      body: PageBody(
        children: [
          const StocklyMark(
            size: 76,
            alignment: Alignment.center,
          ),

          text(
            name,
            size: 25,
            weight: FontWeight.w700,
          ),

          text(category, color: muted),

          Center(
            child: Chip(
              label: Text(
                lowStock ? 'Stock bajo' : 'Disponible',
              ),
              backgroundColor:
                  lowStock ? const Color(0xFFFFEDD5) : soft,
              labelStyle: TextStyle(
                color: lowStock ? warning : primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          StockCard(
            children: [
              _infoRow(
                Icons.payments_outlined,
                'Precio de venta',
                'RD\$ ${price.toStringAsFixed(2)}',
              ),
              const Divider(),
              _infoRow(
                Icons.inventory_2_outlined,
                'Stock actual',
                '$stock unidades',
                color: lowStock ? warning : dark,
              ),
              const Divider(),
              _infoRow(
                Icons.warning_amber_outlined,
                'Stock mínimo',
                '$minimum unidades',
              ),
            ],
          ),

          if (lowStock)
            StockCard(
              color: const Color(0xFFFFF4E5),
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: warning,
                  size: 28,
                ),
                text(
                  'Este producto necesita reposición.',
                  color: warning,
                  weight: FontWeight.w600,
                ),
              ],
            ),

          FilledButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'La edición de productos se '
                    'habilitará al integrar el '
                    'módulo del integrante 2.',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Editar producto'),
          ),
        ],
      ),
    );
  }
}
