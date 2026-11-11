
import 'package:flutter/foundation.dart';
import '../models/demo_product.dart';

// Datos para productos
class ProductListItem {
  final int id;
  final String name;
  final String category;
  final double price;
  final int stock;
  final int minimum;

  const ProductListItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    required this.minimum,
  });

  bool get lowStock => stock <= minimum;
}

// Consultar y eliminar productos.
abstract class ProductListRepository {
  Future<List<ProductListItem>> getProducts();
  Future<void> deleteProduct(int id);
}

// Almacenamiento temporal en memoria.
class InMemoryProductListRepository
    implements ProductListRepository {
  final List<ProductListItem> _items;

  InMemoryProductListRepository({
    List<ProductListItem>? initialProducts,
  }) : _items = List<ProductListItem>.of(
          initialProducts ??
              [
                for (final entry
                    in demoProducts.asMap().entries)
                  ProductListItem(
                    id: entry.key + 1,
                    name: entry.value.name,
                    category: entry.value.category,
                    price: entry.value.price,
                    stock: entry.value.stock,
                    minimum: entry.value.minimum,
                  ),
              ],
        );

  @override
  Future<List<ProductListItem>> getProducts() async {
    return List<ProductListItem>.unmodifiable(_items);
  }

  @override
  Future<void> deleteProduct(int id) async {
    final countBefore = _items.length;

    _items.removeWhere(
      (product) => product.id == id,
    );

    if (_items.length == countBefore) {
      throw StateError('El producto no existe.');
    }
  }
}

// Controlador del listado.
class ProductListController extends ChangeNotifier {
  final ProductListRepository _repository;

  ProductListController(this._repository);

  List<ProductListItem> _products = [];
  String _query = '';
  String _category = 'Todos';
  String? _error;
  bool _isLoading = false;
  bool _disposed = false;

  String get query => _query;
  String get category => _category;
  String? get error => _error;
  bool get isLoading => _isLoading;

  List<String> get categories {
    final values = _products
        .map((product) => product.category)
        .toSet()
        .toList()
      ..sort();

    return ['Todos', ...values];
  }

  // Filtrar por nombre y categoría.
  List<ProductListItem> get filteredProducts {
    return List.unmodifiable(
      _products.where((product) {
        final matchesCategory =
            _category == 'Todos' ||
            product.category == _category;

        final matchesSearch = normalize(
          '${product.name} ${product.category}',
        ).contains(normalize(_query));

        return matchesCategory && matchesSearch;
      }),
    );
  }

  // Evento del buscador.
  void setQuery(String value) {
    _query = value;
    _notify();
  }

  // Evento de filtros.
  void setCategory(String value) {
    if (!categories.contains(value)) return;

    _category = value;
    _notify();
  }

  // Cargar productos.
  Future<void> loadProducts() async {
    _isLoading = true;
    _error = null;
    _notify();

    try {
      _products = await _repository.getProducts();
      _ensureCategoryExists();
    } catch (_) {
      _error = 'No se pudieron cargar los productos.';
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  // Eliminar y actualizar la lista.
  Future<bool> deleteProduct(int id) async {
    if (_isLoading) return false;

    _isLoading = true;
    _error = null;
    _notify();

    try {
      await _repository.deleteProduct(id);
      _products = await _repository.getProducts();
      _ensureCategoryExists();
      return true;
    } catch (_) {
      _error = 'No se pudo eliminar el producto.';
      return false;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  void _ensureCategoryExists() {
    if (_category != 'Todos' &&
        !_products.any(
          (product) => product.category == _category,
        )) {
      _category = 'Todos';
    }
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
