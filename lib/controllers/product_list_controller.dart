
import 'package:flutter/foundation.dart';

import '../models/demo_product.dart' show normalize;
import '../models/product.dart';
import '../repositories/product_repository.dart';

class ProductListController extends ChangeNotifier {
  ProductListController(this._repository);

  final ProductRepository _repository;

  List<Product> _products = [];
  String _query = '';
  String? _category;
  String? _error;
  bool _isLoading = false;
  bool _isDeleting = false;
  bool _disposed = false;

  List<Product> get products => List.unmodifiable(_products);
  String get query => _query;
  String? get category => _category;
  String? get error => _error;
  bool get isLoading => _isLoading;
  bool get isBusy => _isLoading || _isDeleting;

  List<String> get categories => _products
      .map((product) => product.category)
      .toSet()
      .toList()
    ..sort();

  List<Product> get filteredProducts => List.unmodifiable(
    _products.where(
      (product) =>
          (_category == null || product.category == _category) &&
          normalize('${product.name} ${product.category}')
              .contains(normalize(_query)),
    ),
  );

  void setQuery(String value) {
    _query = value;
    _notify();
  }

  void setCategory(String? value) {
    if (value != null && !categories.contains(value)) return;

    _category = value;
    _notify();
  }

  void resetFilters() {
    _query = '';
    _category = null;
    _notify();
  }

  Future<bool> loadProducts() async {
    if (isBusy) return false;

    _isLoading = true;
    _error = null;
    _notify();

    try {
      final loaded = await _repository.getAll();

      if (_disposed) return false;

      _products = loaded;
      _ensureCategoryExists();

      return true;
    } catch (_) {
      _error = 'No se pudieron cargar los productos.';
      return false;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<bool> deleteProduct(int id) async {
    if (isBusy) return false;

    _isDeleting = true;
    _error = null;
    _notify();

    try {
      if (!await _repository.delete(id)) {
        throw StateError('El producto ya no existe.');
      }

      final loaded = await _repository.getAll();

      if (_disposed) return false;

      _products = loaded;
      _ensureCategoryExists();

      return true;
    } catch (_) {
      _error = 'No se pudo eliminar el producto.';
      return false;
    } finally {
      _isDeleting = false;
      _notify();
    }
  }

  void _ensureCategoryExists() {
    if (_category != null &&
        !_products.any(
          (product) => product.category == _category,
        )) {
      _category = null;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
