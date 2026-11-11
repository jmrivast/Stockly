import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockly_v2/controllers/product_list_controller.dart';
import 'package:stockly_v2/models/product.dart';
import 'package:stockly_v2/repositories/product_repository.dart';
import 'package:stockly_v2/views/products_screen.dart';

class DeleteFailure extends InMemoryProductRepository {
  @override
  Future<bool> delete(int id) async => throw StateError('Disco');
}

void main() {
  test('Carga, búsqueda sin tildes, filtros y eliminación', () async {
    final repo = InMemoryProductRepository();
    final saved = await repo.add(
      Product(name: 'Café', category: 'Bebidas', price: 2, stock: 3),
    );
    final controller = ProductListController(repo);
    addTearDown(controller.dispose);
    await controller.loadProducts();
    controller.setQuery('CAFE');
    controller.setCategory('Bebidas');
    expect(controller.filteredProducts, hasLength(1));
    expect(await controller.deleteProduct(saved.id!), isTrue);
    expect(controller.products, isEmpty);
    expect(controller.category, isNull);
    expect(await repo.getAll(), isEmpty);
  });

  test(
    'Un fallo al eliminar conserva el listado y permite reintentar',
    () async {
      final repo = DeleteFailure();
      final saved = await repo.add(
        Product(name: 'Pan', category: 'Comida', price: 1, stock: 2),
      );
      final controller = ProductListController(repo);
      addTearDown(controller.dispose);
      await controller.loadProducts();
      expect(await controller.deleteProduct(saved.id!), isFalse);
      expect(controller.products, hasLength(1));
      expect(controller.error, isNotNull);
      expect(controller.isLoading, isFalse);
    },
  );

  testWidgets('Eliminar pide confirmación y actualiza el inventario', (
    tester,
  ) async {
    final repo = InMemoryProductRepository();
    final saved = await repo.add(
      Product(name: 'Pan', category: 'Comida', price: 1, stock: 2),
    );
    await tester.pumpWidget(
      MaterialApp(home: ProductsScreen(repository: repo)),
    );
    await tester.pumpAndSettle();
    final button = find.byKey(Key('delete-product-${saved.id}'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(await repo.getAll(), hasLength(1));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('Pan'), findsNothing);
    expect(find.text('Producto eliminado.'), findsOneWidget);
    expect(await repo.getAll(), isEmpty);
  });
}
