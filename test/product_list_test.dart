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
    controller.toggleCategory('Bebidas');
    expect(controller.filteredProducts, hasLength(1));
    expect(await controller.deleteProduct(saved.id!), isTrue);
    expect(controller.products, isEmpty);
    expect(controller.selectedCategories, isEmpty);
    expect(await repo.getAll(), isEmpty);
  });

  test(
    'Selección múltiple combina búsqueda y conserva categorías vigentes',
    () async {
      final repo = InMemoryProductRepository();
      final coffee = await repo.add(
        Product(name: 'Café', category: 'Bebidas', price: 2, stock: 3),
      );
      final bread = await repo.add(
        Product(name: 'Pan', category: 'Comida', price: 1, stock: 2),
      );
      await repo.add(
        Product(name: 'Jabón', category: 'Limpieza', price: 3, stock: 4),
      );
      final controller = ProductListController(repo);
      addTearDown(controller.dispose);
      await controller.loadProducts();

      controller.toggleCategory('Bebidas');
      controller.toggleCategory('Comida');
      controller.toggleCategory('Inexistente');
      expect(
        controller.selectedCategories,
        unorderedEquals(['Bebidas', 'Comida']),
      );
      expect(
        controller.filteredProducts.map((p) => p.name),
        unorderedEquals(['Café', 'Pan']),
      );

      controller.setQuery('CAFE');
      expect(controller.filteredProducts.single.name, 'Café');
      controller.toggleCategory(null);
      expect(controller.selectedCategories, isEmpty);
      expect(controller.query, 'CAFE');
      controller.resetFilters();
      expect(controller.query, isEmpty);
      expect(controller.filteredProducts, hasLength(3));

      controller.toggleCategory('Bebidas');
      controller.toggleCategory('Comida');
      expect(await controller.deleteProduct(coffee.id!), isTrue);
      expect(controller.selectedCategories, {'Comida'});
      expect(controller.filteredProducts.single.name, 'Pan');
      await repo.delete(bread.id!);
      await controller.loadProducts();
      expect(controller.selectedCategories, isEmpty);
      expect(controller.filteredProducts.single.name, 'Jabón');
    },
  );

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
    final button = find.byKey(Key('product-menu-${saved.id}'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(await repo.getAll(), hasLength(1));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('Pan'), findsNothing);
    expect(find.text('Producto eliminado.'), findsOneWidget);
    expect(await repo.getAll(), isEmpty);
  });
}
