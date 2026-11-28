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
  await tester.pumpAndSettle();
  final category = find.byType(DropdownButtonFormField<String>);
  await tester.ensureVisible(category);
  await tester.pumpAndSettle();
  expect(category.hitTestable(), findsOneWidget);
  await tester.tap(category);
  await tester.pumpAndSettle();
  final option = find.text('Alimentos').hitTestable();
  expect(option, findsOneWidget);
  await tester.tap(option);
  await tester.pumpAndSettle();
  for (final field in {'name': name, 'price': '12,50', 'stock': '3'}.entries) {
    await tester.enterText(
      find.byKey(Key('product-${field.key}')),
      field.value,
    );
  }
}

Future<void> save(WidgetTester tester) async {
  // Cerrar el teclado y quitar el foco del campo.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();

  // Esperar a que el mensaje anterior deje de cubrir el botón.
  final snackBar = find.byType(SnackBar);
  if (snackBar.evaluate().isNotEmpty) {
    await tester.pump(tester.widget<SnackBar>(snackBar).duration);
    await tester.pumpAndSettle();
  }

  // Localizar el botón Guardar producto.
  final saveButton = find.widgetWithText(FilledButton, 'Guardar producto');

  // Desplazar el formulario hasta el botón.
  await tester.ensureVisible(saveButton);
  await tester.pumpAndSettle();

  // Presionar el botón.
  expect(saveButton.hitTestable(), findsOneWidget);
  await tester.tap(saveButton);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('La categoría Todos se filtra sin confundirse con ver todo', (
    tester,
  ) async {
    final repo = InMemoryProductRepository();
    await repo.addCategory('Alimentos');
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
    await tester.tap(find.widgetWithText(FilterChip, 'Todos'));
    await tester.pumpAndSettle();
    expect(find.text('Especial'), findsOneWidget);
    expect(find.text('Otro'), findsNothing);
    await tester.tap(find.widgetWithText(FilterChip, 'Todas las categorías'));
    await tester.pumpAndSettle();
    expect(find.text('Otro'), findsOneWidget);
  });

  testWidgets('Agregar y editar actualiza inventario y muestra éxito', (
    tester,
  ) async {
    final repo = InMemoryProductRepository();
    await repo.addCategory('Alimentos');
    await tester.pumpWidget(
      MaterialApp(home: ProductsScreen(repository: repo)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agregar producto'));
    await tester.pumpAndSettle();
    await fill(tester);
    await tester.enterText(
      find.byKey(const Key('product-stock')),
      '9223372036854775807',
    );
    await tester.ensureVisible(find.byTooltip('Aumentar cantidad'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Aumentar cantidad').hitTestable(), findsOneWidget);
    await tester.tap(find.byTooltip('Aumentar cantidad'));
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('product-stock')))
          .controller!
          .text,
      '9223372036854775807',
    );
    await tester.enterText(find.byKey(const Key('product-stock')), '3');
    await tester.tap(find.byTooltip('Aumentar cantidad'));
    await tester.tap(find.byTooltip('Disminuir cantidad'));
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('product-stock')))
          .controller!
          .text,
      '3',
    );
    await save(tester);
    expect(find.text('Café nuevo'), findsOneWidget);
    expect(find.text('Producto agregado.'), findsOneWidget);
    await tester.ensureVisible(find.byTooltip('Opciones de Café nuevo'));
    await tester.tap(find.byTooltip('Opciones de Café nuevo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar'));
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
    await repo.addCategory('Alimentos');
    await tester.pumpWidget(
      MaterialApp(home: AddProductScreen(repository: repo)),
    );
    await tester.pumpAndSettle();
    await save(tester);
    expect(find.text('Introduce un nombre.'), findsOneWidget);
    expect(find.text('Selecciona una categoría.'), findsOneWidget);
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
    final repo = FailingRepository();
    await repo.addCategory('Alimentos');
    await tester.pumpWidget(
      MaterialApp(home: AddProductScreen(repository: repo)),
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
