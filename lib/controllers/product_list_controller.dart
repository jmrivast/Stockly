import 'package:flutter/foundation.dart';

import '../utils/normalize.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';

// Controlador para administrar el listado de productos
class ProductListController extends ChangeNotifier {
  final ProductRepository _repository;

  ProductListController(this._repository);

  List<Product> _products = [];
  String _query = '';
  final Set<String> _selectedCategories = {};
  String? _error;
  bool _isLoading = false;
  bool _disposed = false;

  List<Product> get products => List.unmodifiable(_products);
  String get query => _query;
  Set<String> get selectedCategories => Set.unmodifiable(_selectedCategories);
  String? get error => _error;
  bool get isLoading => _isLoading;

  // Obtener sin repetir
  List<String> get categories {
    final values = _products.map((product) => product.category).toSet().toList()
      ..sort();

    return values;
  }

  // Filtrar productos por nombre y categoria
  List<Product> get filteredProducts {
    return List.unmodifiable(
      _products.where((product) {
        final matchesCategory =
            _selectedCategories.isEmpty ||
            _selectedCategories.contains(product.category);

        final matchesSearch = normalize('${product.name} ${product.category}')
            .contains(normalize(_query));

        return matchesCategory && matchesSearch;
      }),
    );
  }

  void setQuery(String value) {
    _query = value;
    _notify();
  }

  void toggleCategory(String? value) {
    if (value != null && !categories.contains(value)) {
      return;
    }

    if (value == null) {
      _selectedCategories.clear();
    } else if (!_selectedCategories.remove(value)) {
      _selectedCategories.add(value);
    }
    _notify();
  }

  // Restablecer la busqueda y los filtros
  void resetFilters() {
    _query = '';
    _selectedCategories.clear();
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
      _ensureCategoriesExist();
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

      if (!_disposed) {
        _products = _products.where((product) => product.id != id).toList();
        _ensureCategoriesExist();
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

  // Conservar solo las categorías seleccionadas que aún tienen productos.
  void _ensureCategoriesExist() {
    _selectedCategories.retainAll(categories);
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
