import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';
import 'edit_product_screen.dart';
import 'shared.dart';
import 'product_photo_picker.dart';

/// Consulta por id para mostrar los datos persistidos también después de editar.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.repository,
    required this.productId,
  });
  final ProductRepository repository;
  final int productId;
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Future<Product?> _loading;
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _loading = widget.repository.findById(widget.productId);
  }

  Future<void> _edit(Product product) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            EditProductScreen(repository: widget.repository, product: product),
      ),
    );
    if (!mounted || saved != true) return;
    setState(_reload);
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Producto actualizado.')));
  }

  Widget _infoRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        Text(label, style: const TextStyle(color: muted)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detalle de producto')),
    body: FutureBuilder<Product?>(
      future: _loading,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: TextButton(
              onPressed: () => setState(_reload),
              child: const Text('No se pudo cargar el producto. Reintentar'),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final product = snapshot.data;
        if (product == null) {
          return const Center(child: Text('El producto ya no existe.'));
        }
        return PageBody(
          children: [
            Center(
              child: ProductPhoto(
                imagePath: product.imagePath,
                width: 180,
                height: 180,
              ),
            ),
            text(product.name, size: 25, weight: FontWeight.w700),
            text(product.category, color: muted),
            Center(
              child: Chip(
                label: Text(product.lowStock ? 'Stock bajo' : 'Disponible'),
                backgroundColor: product.lowStock
                    ? const Color(0xFFFFEDD5)
                    : soft,
              ),
            ),
            StockCard(
              children: [
                _infoRow(
                  'Precio de venta',
                  'RD\$ ${product.price.toStringAsFixed(2)} ${product.priceLabel}',
                ),
                const Divider(),
                _infoRow('Stock actual', product.stockLabel),
                const Divider(),
                _infoRow('Stock mínimo', product.minimumLabel),
              ],
            ),
            if (product.saleType == SaleType.size)
              StockCard(
                children: [
                  const Text(
                    'Existencias por talla',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  for (final v in product.variants)
                    _infoRow(v.label, '${v.stock} unidades'),
                ],
              ),
            if (product.lowStock)
              StockCard(
                color: const Color(0xFFFFF4E5),
                children: [
                  const Icon(Icons.warning_amber_rounded, color: warning),
                  text('Este producto necesita reposición.', color: warning),
                ],
              ),
            FilledButton.icon(
              onPressed: () => _edit(product),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Editar producto'),
            ),
          ],
        );
      },
    ),
  );
}
