
import '../models/demo_product.dart';

class DashboardController {
  final List<DemoProduct> products;

  DashboardController({
    List<DemoProduct>? products,
  }) : products = products ?? demoProducts;

  // Total de productos registrados.
  int get totalProducts => products.length;

  // Productos con existencias bajas.
  int get lowStockCount =>
      products.where((p) => p.lowStock).length;

  // Cantidad de categorías diferentes.
  int get categoryCount =>
      products.map((p) => p.category).toSet().length;

  // Lista de productos que necesitan reposición.
  List<DemoProduct> get lowStockProducts =>
      List.unmodifiable(
        products.where((p) => p.lowStock),
      );

  // Unidades totales disponibles.
  int get totalUnits =>
      products.fold<int>(0, (sum, p) => sum + p.stock);
}
