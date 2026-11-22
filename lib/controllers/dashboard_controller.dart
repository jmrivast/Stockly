import '../models/product.dart';

class DashboardController {
  final List<Product> products;

  DashboardController({required List<Product> products})
    : products = List.unmodifiable(products);

  // Total de productos registrados.
  int get totalProducts => products.length;

  // Productos con existencias bajas.
  int get lowStockCount => products.where((p) => p.lowStock).length;

  // Cantidad de categorías diferentes.
  int get categoryCount => products.map((p) => p.category).toSet().length;

  // Lista de productos que necesitan reposición.
  List<Product> get lowStockProducts =>
      List.unmodifiable(products.where((p) => p.lowStock));

  // Unidades totales disponibles.
  int get totalUnits => products
      .where((p) => p.saleType != SaleType.weight)
      .fold<int>(0, (sum, p) => sum + p.stock);
}
