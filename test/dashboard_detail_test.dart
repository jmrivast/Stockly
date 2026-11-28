import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockly_v2/controllers/dashboard_controller.dart';
import 'package:stockly_v2/models/product.dart';
import 'package:stockly_v2/repositories/product_repository.dart';
import 'package:stockly_v2/views/dashboard_screen.dart';
import 'package:stockly_v2/views/products_screen.dart';
import 'package:stockly_v2/views/product_detail_screen.dart';

void main() {
  test('Indicadores se calculan con datos reales y mínimo inclusivo', () {
    final controller = DashboardController(
      products: [
        Product(name: 'Pan', category: 'Comida', price: 1, stock: 5),
        Product(name: 'Agua', category: 'Bebidas', price: 2, stock: 10),
      ],
    );
    expect(controller.totalProducts, 2);
    expect(controller.totalUnits, 15);
    expect(controller.categoryCount, 2);
    expect(controller.lowStockCount, 1);
    expect(controller.lowStockProducts.single.name, 'Pan');
    expect(DashboardController(products: []).totalUnits, 0);
  });

  testWidgets('Panel abre detalle, edita y actualiza sus alertas', (
    tester,
  ) async {
    final repo = InMemoryProductRepository();
    await repo.add(
      Product(name: 'Pan', category: 'Comida', price: 1, stock: 2),
    );
    await tester.pumpWidget(
      MaterialApp(home: DashboardScreen(repository: repo)),
    );
    await tester.pumpAndSettle();
    final detail = find.text('Ver detalle');
    await tester.ensureVisible(detail);
    final detailButton = find.ancestor(
      of: detail,
      matching: find.byType(TextButton),
    );
    expect(
      tester.getTopLeft(detailButton).dx,
      tester.getTopLeft(find.text('Pan')).dx,
    );
    await tester.tap(detail);
    await tester.pumpAndSettle();
    expect(find.text('Detalle de producto'), findsOneWidget);
    await tester.ensureVisible(find.text('Editar producto'));
    await tester.tap(find.text('Editar producto'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('product-stock')), '20');
    await tester.ensureVisible(find.text('Guardar producto'));
    await tester.tap(find.text('Guardar producto'));
    await tester.pumpAndSettle();
    expect(find.text('20 unidades'), findsOneWidget);
    expect(find.text('Disponible'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Ver detalle'), findsNothing);
    expect(
      find.text('Todos los productos tienen existencias suficientes.'),
      findsOneWidget,
    );
  });

  testWidgets('Listado abre detalle y maneja un id inexistente', (
    tester,
  ) async {
    final repo = InMemoryProductRepository();
    await repo.add(
      Product(name: 'Pan', category: 'Comida', price: 1, stock: 2),
    );
    await tester.pumpWidget(
      MaterialApp(home: ProductsScreen(repository: repo)),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Opciones de Pan'));
    await tester.tap(find.byTooltip('Opciones de Pan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Detalles'));
    await tester.pumpAndSettle();
    expect(find.text('Detalle de producto'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      MaterialApp(home: ProductDetailScreen(repository: repo, productId: 999)),
    );
    await tester.pumpAndSettle();
    expect(find.text('El producto ya no existe.'), findsOneWidget);
  });
}
