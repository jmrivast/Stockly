
import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../controllers/product_list_controller.dart';
import 'shared.dart';

class ProductsScreen extends StatefulWidget {
  final ProductListRepository? repository;

  final void Function(
    BuildContext context,
    ProductListItem product,
  )? onProductTap;

  final void Function(BuildContext context)? onAddProduct;

  const ProductsScreen({
    super.key,
    this.repository,
    this.onProductTap,
    this.onAddProduct,
  });

  @override
  State<ProductsScreen> createState() =>
      _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late final ProductListController _controller;

  @override
  void initState() {
    super.initState();

    _controller = ProductListController(
      widget.repository ??
          InMemoryProductListRepository(),
    );

    _controller.addListener(_refreshView);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.loadProducts();
      }
    });
  }

  void _refreshView() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_refreshView);
    _controller.dispose();
    super.dispose();
  }

  // Confirmar antes de eliminar.
  Future<void> _confirmDelete(
    ProductListItem product,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text(
          '¿Deseas eliminar "${product.name}" '
          'del inventario? '
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) {
      return;
    }

    final success = await _controller.deleteProduct(
      product.id,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Producto "${product.name}" eliminado.'
                : (_controller.error ??
                    'Ocurrió un error al eliminar.'),
          ),
        ),
      );
  }

  // Mostrar datos del producto seleccionado.
  void _openProduct(ProductListItem product) {
    if (widget.onProductTap != null) {
      widget.onProductTap!(context, product);
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(product.name),
        content: Text(
          'Categoría: ${product.category}\n'
          'Precio: RD\$ ${product.price.toStringAsFixed(2)}\n'
          'Stock actual: ${product.stock} unidades\n'
          'Stock mínimo: ${product.minimum} unidades',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  // Diseñar las tarjetas de productos.
  Widget _productCard(ProductListItem product) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('product-${product.id}'),
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openProduct(product),
        child: StockCard(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: soft,
                    borderRadius:
                        BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    color: primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: dark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${product.category} · '
                        'RD\$ ${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: muted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${product.stock} unidades'
                        '${product.lowStock ? ' · Stock bajo' : ''}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: product.lowStock
                              ? warning
                              : primary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: Key('delete-${product.id}'),
                  tooltip: 'Eliminar ${product.name}',
                  onPressed: _controller.isLoading
                      ? null
                      : () => _confirmDelete(product),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = _controller.filteredProducts;

    return Scaffold(
      bottomNavigationBar:
          const StockNavigation(selected: 1),
      body: PageBody(
        children: [
          Align(
            alignment: Alignment.center,
            child: TextButton.icon(
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacementNamed(
                    context,
                    '/dashboard',
                  );
                }
              },
              icon: const Icon(Icons.chevron_left),
              label: const Text('Panel general'),
            ),
          ),

          text(
            'Productos',
            size: 28,
            weight: FontWeight.w700,
          ),

          text(
            'Consulta y organiza tu inventario.',
            color: muted,
          ),

          Row(
            children: [
              const Expanded(
                child: Text(
                  'Buscar producto',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Actualizar lista',
                onPressed: _controller.isLoading
                    ? null
                    : () => _controller.loadProducts(),
                icon: const Icon(
                  Icons.refresh,
                  color: primary,
                ),
              ),
            ],
          ),

          // Campo de búsqueda.
          TextField(
            key: const Key('search'),
            onChanged: _controller.setQuery,
            decoration: const InputDecoration(
              hintText:
                  'Buscar por nombre o categoría',
              prefixIcon: Icon(Icons.search),
            ),
          ),

          // Filtros.
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final category
                  in _controller.categories)
                ChoiceChip(
                  label: Text(category),
                  selected:
                      category == _controller.category,
                  onSelected: (_) =>
                      _controller.setCategory(category),
                ),
            ],
          ),

          text(
            '${products.length} '
            'producto${products.length == 1 ? '' : 's'} '
            'encontrado${products.length == 1 ? '' : 's'}',
            size: 12,
            color: muted,
          ),

          // Formulario pendiente del integrante 2.
          FilledButton.icon(
            onPressed: () {
              if (widget.onAddProduct != null) {
                widget.onAddProduct!(context);
              } else {
                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Formulario de productos pendiente '
                      'de integración.',
                    ),
                  ),
                );
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('Agregar producto'),
          ),

          if (_controller.isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),

          if (_controller.error != null)
            StockCard(
              children: [
                text(
                  _controller.error!,
                  color: Colors.red,
                ),
                TextButton(
                  onPressed: () =>
                      _controller.loadProducts(),
                  child: const Text('Reintentar'),
                ),
              ],
            ),

          if (!_controller.isLoading &&
              _controller.error == null &&
              products.isEmpty)
            StockCard(
              children: [
                text(
                  'No encontramos productos',
                  size: 16,
                  weight: FontWeight.w600,
                ),
                text(
                  'Prueba con otro nombre o categoría.',
                  color: muted,
                ),
              ],
            ),

          for (final product in products)
            _productCard(product),
        ],
      ),
    );
  }
}
