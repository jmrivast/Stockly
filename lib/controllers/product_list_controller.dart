
import 'package:flutter/foundation.dart';

import '../models/demo_product.dart' show normalize;
import '../models/product.dart';
import '../repositories/product_repository.dart';

// Controlador para administrar el listado de productos
class ProductListController extends ChangeNotifier {
  final ProductRepository _repository;

  ProductListController(this._repository);

  List<Product> _products = [];
  String _query = '';
  String? _category;
  String? _error;
  bool _isLoading = false;
  bool _disposed = false;

  List<Product> get products => List.unmodifiable(_products);
  String get query => _query;
  String? get category => _category;
  String? get error => _error;
  bool get isLoading => _isLoading;

  // Obtener sin repetir
  List<String> get categories {
    final values = _products
        .map((product) => product.category)
        .toSet()
        .toList()
      ..sort();

    return values;
  }

  // Filtrar productos por nombre y categoria
  List<Product> get filteredProducts {
    return List.unmodifiable(
      _products.where((product) {
        final matchesCategory =
            _category == null ||
            product.category == _category;

        final matchesSearch = normalize(
          '${product.name} ${product.category}',
        ).contains(normalize(_query));

        return matchesCategory && matchesSearch;
      }),
    );
  }

  void setQuery(String value) {
    _query = value;
    _notify();
  }

  void setCategory(String? value) {
    if (value != null && !categories.contains(value)) {
      return;
    }

    _category = value;
    _notify();
  }

  // Restablecer la busqueda y los filtros
  void resetFilters() {
    _query = '';
    _category = null;
    _notify();
  }

  // Cargar productos SQLite
  Future<void> loadProducts() async {
    if (_isLoading || _disposed) return;

    _isLoading = true;
    _error = null;
    _notify();

    try {
      final products = await _repository.getAll();

      if (_disposed) return;

      _products = products;
      _ensureCategoryExists();
    } catch (_) {
      if (!_disposed) {
        _error = 'No se pudieron cargar los productos.';
      }
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  // Eliminar producto de SQLite y actualizar la lista
  Future<bool> deleteProduct(int id) async {
    if (_isLoading || _disposed) return false;

    _isLoading = true;
    _error = null;
    _notify();

    try {
      final deleted = await _repository.delete(id);

      if (!deleted) {
        throw StateError('El producto no existe.');
      }

      final products = await _repository.getAll();

      if (!_disposed) {
        _products = products;
        _ensureCategoryExists();
      }

      return true;
    } catch (_) {
      if (!_disposed) {
        _error = 'No se pudo eliminar el producto.';
      }
      return false;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  // Verificar que la categoria seleccionada exista
  void _ensureCategoryExists() {
    if (_category != null &&
        !_products.any(
          (product) => product.category == _category,
        )) {
      _category = null;
    }
  }

  // Notificar los cambios a la interfaz.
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
