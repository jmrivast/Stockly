
import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../controllers/product_list_controller.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';
import '../data/app_repository.dart';
import 'add_product_screen.dart';
import 'edit_product_screen.dart';
import 'shared.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, this.repository});

  final ProductRepository? repository;

  @override
  State<ProductsScreen> createState() =>
      _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late final ProductListController _controller;
  final _search = TextEditingController();

  ProductRepository get _repository =>
      widget.repository ?? appProductRepository;

  @override
  void initState() {
    super.initState();
    _controller = ProductListController(_repository);
    _controller.loadProducts();
  }

  @override
  void dispose() {
    _search.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _back() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(
        context,
        '/dashboard',
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }

  // Abrir formulario de agregar o editar
  Future<void> _openForm([Product? product]) async {
    if (_controller.isLoading) return;

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => product == null
            ? AddProductScreen(repository: _repository)
            : EditProductScreen(
                repository: _repository,
                product: product,
              ),
      ),
    );

    if (!mounted || saved != true) return;

    _search.clear();
    _controller.resetFilters();
    await _controller.loadProducts();

    if (!mounted) return;

    _showMessage(
      _controller.error != null
          ? 'No se pudo actualizar el listado.'
          : product == null
              ? 'Producto agregado.'
              : 'Producto actualizado.',
    );
  }

  // Confirmar antes de eliminar
  Future<void> _confirmDelete(Product product) async {
    if (_controller.isLoading || product.id == null) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text(
          '¿Seguro que deseas eliminar "${product.name}"? '
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    final deleted = await _controller.deleteProduct(
      product.id!,
    );

    if (!mounted) return;

    if (deleted) {
      _search.clear();
      _controller.resetFilters();
    }

    _showMessage(
      deleted
          ? 'Producto eliminado.'
          : (_controller.error ??
              'No se pudo eliminar el producto.'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final products = _controller.filteredProducts;

        return Scaffold(
          bottomNavigationBar:
              const StockNavigation(selected: 1),
          body: PageBody(
            children: [
              Align(
                alignment: Alignment.center,
                child: TextButton.icon(
                  onPressed: _back,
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

              FilledButton.icon(
                onPressed: _controller.isLoading
                    ? null
                    : () => _openForm(),
                icon: const Icon(Icons.add),
                label: const Text('Agregar producto'),
              ),

              text(
                'Buscar producto',
                size: 13,
                weight: FontWeight.w500,
                align: TextAlign.left,
              ),

              TextField(
                key: const Key('search'),
                controller: _search,
                onChanged: _controller.setQuery,
                decoration: const InputDecoration(
                  hintText: 'Buscar por nombre o categoría',
                  prefixIcon: Icon(Icons.search),
                ),
              ),

              // Filtros por categoria
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final category in <String?>[
                    null,
                    ..._controller.categories,
                  ])
                    ChoiceChip(
                      label: Text(
                        category ?? 'Todas las categorías',
                      ),
                      selected:
                          category == _controller.category,
                      onSelected: (_) =>
                          _controller.setCategory(category),
                    ),
                ],
              ),

              // Indicador de carga
              if (_controller.isLoading)
                const Center(
                  child: CircularProgressIndicator(),
                ),

              if (_controller.error != null)
                StockCard(
                  children: [
                    text(
                      _controller.error!,
                      color: warning,
                    ),
                    TextButton(
                      onPressed: () =>
                          _controller.loadProducts(),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),

              text(
                '${products.length} productos',
                size: 12,
                color: muted,
              ),

              if (products.isEmpty &&
                  !_controller.isLoading &&
                  _controller.error == null)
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

              // productos.
              for (final product in products)
                StockCard(
                  children: [
                    text(
                      product.name,
                      size: 16,
                      weight: FontWeight.w600,
                    ),

                    TextButton.icon(
                      onPressed: _controller.isLoading
                          ? null
                          : () => _openForm(product),
                      icon: const Icon(
                        Icons.edit_outlined,
                      ),
                      label: Text(
                        'Editar ${product.name}',
                      ),
                    ),

                    TextButton.icon(
                      key: Key(
                        'delete-product-${product.id}',
                      ),
                      onPressed: _controller.isLoading
                          ? null
                          : () => _confirmDelete(product),
                      icon: const Icon(
                        Icons.delete_outline,
                      ),
                      label: Text(
                        'Eliminar ${product.name}',
                      ),
                    ),

                    text(
                      '${product.category} · RD\$ '
                      '${product.price.toStringAsFixed(2)}',
                      size: 12,
                      color: muted,
                    ),

                    text(
                      '${product.stock} unidades'
                      '${product.lowStock ? ' · Stock bajo' : ''}',
                      size: 12,
                      weight: FontWeight.w500,
                      color: product.lowStock
                          ? warning
                          : primary,
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}
