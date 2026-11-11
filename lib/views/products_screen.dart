
import 'package:flutter/material.dart';

import '../config/app_config.dart';
import 'shared.dart';
import '../models/demo_product.dart' show normalize;
import '../models/product.dart';
import '../repositories/product_repository.dart';
import '../data/app_repository.dart';
import 'add_product_screen.dart';
import 'edit_product_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, this.repository});

  final ProductRepository? repository;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _query = '';
  String? _category;

  ProductRepository get _repository =>
      widget.repository ?? appProductRepository;

  late Future<List<Product>> _loading;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => _loading = _repository.getAll();

  Future<void> _openForm([Product? product]) async {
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

    setState(() {
      _category = null;
      _query = '';
      _reload();
    });

    _search.clear();

    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          product == null
              ? 'Producto agregado.'
              : 'Producto actualizado.',
        ),
      ),
    );
  }

  // Solicita confirmación antes de eliminar un producto.
  Future<void> _confirmDelete(Product product) async {
    if (product.id == null) return;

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

    try {
      // Elimina el producto usando el repositorio SQLite.
      final deleted = await _repository.delete(product.id!);

      if (!mounted) return;

      if (!deleted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('El producto ya no existe.'),
          ),
        );
        return;
      }

      // Actualiza el listado después de eliminar.
      setState(() {
        _category = null;
        _query = '';
        _reload();
      });

      _search.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Producto eliminado.'),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo eliminar el producto.'),
        ),
      );
    }
  }

  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: _loading,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Productos'),
            ),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'No se pudo cargar el inventario.',
                  ),
                  TextButton(
                    onPressed: () => setState(_reload),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final allProducts = snapshot.data!;

        final products = allProducts
            .where(
              (p) =>
                  (_category == null ||
                      p.category == _category) &&
                  normalize(
                    '${p.name} ${p.category}',
                  ).contains(normalize(_query)),
            )
            .toList();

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
                  icon: const Icon(
                    Icons.chevron_left,
                  ),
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
                onPressed: () => _openForm(),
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
                onChanged: (v) =>
                    setState(() => _query = v),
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
                  for (final c in <String?>{
                    null,
                    ...allProducts.map((p) => p.category),
                  })
                    ChoiceChip(
                      label: Text(
                        c ?? 'Todas las categorías',
                      ),
                      selected: c == _category,
                      onSelected: (_) =>
                          setState(() => _category = c),
                    ),
                ],
              ),

              text(
                '${products.length} productos',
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
                    text(
                      'Prueba con otro nombre o categoría.',
                      color: muted,
                    ),
                  ],
                ),

              for (final p in products)
                StockCard(
                  children: [
                    text(
                      p.name,
                      size: 16,
                      weight: FontWeight.w600,
                    ),

                    TextButton.icon(
                      onPressed: () => _openForm(p),
                      icon: const Icon(
                        Icons.edit_outlined,
                      ),
                      label: Text('Editar ${p.name}'),
                    ),

                    // Nuevo botón de eliminación.
                    TextButton.icon(
                      key: Key('delete-product-${p.id}'),
                      onPressed: () => _confirmDelete(p),
                      icon: const Icon(
                        Icons.delete_outline,
                      ),
                      label: Text('Eliminar ${p.name}'),
                    ),

                    text(
                      '${p.category}  ·  RD\$ ${p.price.toStringAsFixed(2)}',
                      size: 12,
                      color: muted,
                    ),

                    text(
                      '${p.stock} unidades'
                      '${p.lowStock ? ' · Stock bajo' : ''}',
                      size: 12,
                      weight: FontWeight.w500,
                      color: p.lowStock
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
