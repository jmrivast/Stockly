import 'product_detail_screen.dart';

import 'dart:async';

import '../repositories/firestore_product_repository.dart';
import 'product_filter_summary.dart';
import 'product_photo_picker.dart';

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
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  StreamSubscription? _changes;
  late final ProductListController _controller;
  final _search = TextEditingController();

  ProductRepository get _repository =>
      widget.repository ?? appProductRepository;

  @override
  void initState() {
    super.initState();
    _controller = ProductListController(_repository);
    _controller.loadProducts();
    if (_repository case final FirestoreProductRepository remote) {
      _changes = remote.products.snapshots().listen(
        (_) => _controller.loadProducts(),
      );
    }
  }

  @override
  void dispose() {
    _changes?.cancel();
    _search.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _back() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, '/dashboard');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // Abrir formulario de agregar o editar
  Future<void> _openForm([Product? product]) async {
    if (_controller.isLoading) return;

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => product == null
            ? AddProductScreen(repository: _repository)
            : EditProductScreen(repository: _repository, product: product),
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

  Future<void> _openDetail(Product product) async {
    if (_controller.isLoading || product.id == null) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          repository: _repository,
          productId: product.id!,
        ),
      ),
    );
    if (mounted) await _controller.loadProducts();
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
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('¿Seguro que deseas eliminar "${product.name}"?'),
            const SizedBox(height: 16),
            Text(
              'Esta acción no se puede deshacer.',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancelar', maxLines: 1, softWrap: false),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    minimumSize: const Size(0, 48),
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  ),
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Eliminar', maxLines: 1, softWrap: false),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    final deleted = await _controller.deleteProduct(product.id!);

    if (!mounted) return;

    if (deleted) {
      _search.clear();
      _controller.resetFilters();
    }

    _showMessage(
      deleted
          ? 'Producto eliminado.'
          : (_controller.error ?? 'No se pudo eliminar el producto.'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final products = _controller.filteredProducts;

        return Scaffold(
          bottomNavigationBar: const StockNavigation(selected: 1),
          body: PageBody(
            maxWidth: 720,
            children: [
              Align(
                alignment: Alignment.center,
                child: TextButton.icon(
                  onPressed: _back,
                  icon: const Icon(Icons.chevron_left),
                  label: const Text('Panel general'),
                ),
              ),

              text('Productos', size: 28, weight: FontWeight.w700),

              text('Consulta y organiza tu inventario.', color: muted),

              FilledButton.icon(
                onPressed: _controller.isLoading ? null : () => _openForm(),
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
                decoration: InputDecoration(
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpiar búsqueda',
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _search.clear();
                            _controller.setQuery('');
                          },
                        ),
                  hintText: 'Buscar por nombre o categoría',
                  prefixIcon: Icon(Icons.search),
                ),
              ),

              SingleChildScrollView(
                key: const Key('category-filters'),
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final category in <String?>[
                      null,
                      ..._controller.categories,
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(category ?? 'Todas las categorías'),
                          selected: category == null
                              ? _controller.selectedCategories.isEmpty
                              : _controller.selectedCategories.contains(
                                  category,
                                ),
                          onSelected: (_) =>
                              _controller.toggleCategory(category),
                        ),
                      ),
                  ],
                ),
              ),

              // Indicador de carga
              if (_controller.isLoading)
                const Center(child: CircularProgressIndicator()),

              if (_controller.error != null)
                StockCard(
                  children: [
                    text(_controller.error!, color: warning),
                    TextButton(
                      onPressed: () => _controller.loadProducts(),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),

              ProductFilterSummary(
                visibleCount: products.length,
                lowStockCount: products
                    .where((product) => product.lowStock)
                    .length,
                hasActiveFilters:
                    _controller.query.isNotEmpty ||
                    _controller.selectedCategories.isNotEmpty,
                onClear: () {
                  _search.clear();
                  _controller.resetFilters();
                },
              ),

              if (products.isEmpty &&
                  !_controller.isLoading &&
                  _controller.error == null)
                StockCard(
                  children: [
                    text(
                      _controller.products.isEmpty
                          ? 'Tu inventario está vacío'
                          : 'No encontramos productos',
                      size: 16,
                      weight: FontWeight.w600,
                    ),
                    text(
                      _controller.products.isEmpty
                          ? 'Pulsa Agregar producto para comenzar.'
                          : 'Prueba con otro nombre o categoría.',
                      color: muted,
                    ),
                  ],
                ),

              // productos.
              for (final product in products)
                StockCard(
                  children: [
                    Row(
                      children: [
                        ProductPhoto(
                          imagePath: product.imagePath,
                          width: 56,
                          height: 56,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              text(
                                product.name,
                                size: 18,
                                weight: FontWeight.w600,
                                align: TextAlign.left,
                              ),
                              text(
                                product.category,
                                align: TextAlign.left,
                                size: 12,
                                color: muted,
                              ),

                              Text(
                                'RD\$\u00a0${product.price.toStringAsFixed(2)} ${product.priceLabel}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: muted,
                                ),
                              ),
                              text(
                                '${product.stockLabel}'
                                '${product.lowStock ? ' · Stock bajo' : ''}',
                                align: TextAlign.left,
                                size: 12,
                                weight: FontWeight.w500,
                                color: product.lowStock ? warning : primary,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              iconSize: 20,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 40,
                                minHeight: 48,
                              ),
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Ver detalle de ${product.name}',
                              onPressed: _controller.isLoading
                                  ? null
                                  : () => _openDetail(product),
                              icon: const Icon(Icons.info_outline),
                            ),
                            IconButton(
                              iconSize: 20,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 40,
                                minHeight: 48,
                              ),
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Editar ${product.name}',
                              onPressed: _controller.isLoading
                                  ? null
                                  : () => _openForm(product),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              iconSize: 20,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 40,
                                minHeight: 48,
                              ),
                              visualDensity: VisualDensity.compact,
                              key: Key('delete-product-${product.id}'),
                              tooltip: 'Eliminar ${product.name}',
                              color: Theme.of(context).colorScheme.error,
                              onPressed: _controller.isLoading
                                  ? null
                                  : () => _confirmDelete(product),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      ],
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
