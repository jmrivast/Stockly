import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockly_v2/models/product.dart';
import 'package:stockly_v2/repositories/product_repository.dart';
import 'package:stockly_v2/views/products_screen.dart';
import 'package:stockly_v2/views/add_product_screen.dart';

class FailingRepository extends InMemoryProductRepository {
  @override
  Future<Product> add(Product product) async =>
      throw StateError('Error de disco');
}

Future<void> fill(WidgetTester tester, {String name = 'Café nuevo'}) async {
  for (final field in {
    'name': name,
    'category': 'Alimentos',
    'price': '12,50',
    'stock': '3',
  }.entries) {
    await tester.enterText(
      find.byKey(Key('product-${field.key}')),
      field.value,
    );
  }
}

Future<void> save(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Guardar producto'));
  await tester.tap(find.text('Guardar producto'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('La categoría Todos se filtra sin confundirse con ver todo', (
    tester,
  ) async {
    final repo = InMemoryProductRepository();
    await repo.add(
      Product(name: 'Especial', category: 'Todos', price: 1, stock: 1),
    );
    await repo.add(
      Product(name: 'Otro', category: 'Bebidas', price: 2, stock: 2),
    );
    await tester.pumpWidget(
      MaterialApp(home: ProductsScreen(repository: repo)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Todos'));
    await tester.pumpAndSettle();
    expect(find.text('Especial'), findsOneWidget);
    expect(find.text('Otro'), findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Todas las categorías'));
    await tester.pumpAndSettle();
    expect(find.text('Otro'), findsOneWidget);
  });

  testWidgets('Agregar y editar actualiza inventario y muestra éxito', (
    tester,
  ) async {
    final repo = InMemoryProductRepository();
    await tester.pumpWidget(
      MaterialApp(home: ProductsScreen(repository: repo)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agregar producto'));
    await tester.pumpAndSettle();
    await fill(tester);
    await save(tester);
    expect(find.text('Café nuevo'), findsOneWidget);
    expect(find.text('Producto agregado.'), findsOneWidget);
    await tester.ensureVisible(find.text('Editar Café nuevo'));
    await tester.tap(find.text('Editar Café nuevo'));
    await tester.pumpAndSettle();
    expect(find.text('12.5'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('product-name')),
      'Café editado',
    );
    await save(tester);
    expect(find.text('Café editado'), findsOneWidget);
    expect(find.text('Café nuevo'), findsNothing);
    expect(find.text('Producto actualizado.'), findsOneWidget);
    final products = await repo.getAll();
    expect(products, hasLength(1));
    expect(products.single.price, 12.5);
  });

  testWidgets('Validaciones impiden datos inválidos', (tester) async {
    final repo = InMemoryProductRepository();
    await tester.pumpWidget(
      MaterialApp(home: AddProductScreen(repository: repo)),
    );
    await save(tester);
    expect(find.text('Introduce un nombre.'), findsOneWidget);
    expect(find.text('Introduce una categoría.'), findsOneWidget);
    await fill(tester);
    for (final value in ['-1', 'NaN', 'Infinity', 'abc']) {
      await tester.enterText(find.byKey(const Key('product-price')), value);
      await save(tester);
      expect(
        find.text('Introduce un precio válido (0 o mayor).'),
        findsOneWidget,
      );
    }
    await tester.enterText(find.byKey(const Key('product-price')), '0');
    for (final value in ['-1', '1.5', 'abc']) {
      await tester.enterText(find.byKey(const Key('product-stock')), value);
      await save(tester);
      expect(
        find.text('Introduce una cantidad entera no negativa.'),
        findsOneWidget,
      );
    }
    expect(await repo.getAll(), isEmpty);
  });

  testWidgets('Fallo al guardar mantiene datos para reintentar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: AddProductScreen(repository: FailingRepository())),
    );
    await fill(tester);
    await save(tester);
    expect(
      find.text('No se pudo guardar el producto. Intenta nuevamente.'),
      findsOneWidget,
    );
    expect(find.text('Café nuevo'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Guardar producto'),
          )
          .onPressed,
      isNotNull,
    );
  });
}
