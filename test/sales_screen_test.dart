import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockly_v2/models/product.dart';
import 'package:stockly_v2/repositories/product_repository.dart';
import 'package:stockly_v2/repositories/sale_repository.dart';
import 'package:stockly_v2/views/sales_screen.dart';

void main() {
  testWidgets('Venta avisa antes de superar el stock reservado en el carrito', (
    tester,
  ) async {
    final products = InMemoryProductRepository();
    await products.add(
      Product(name: 'Pan', category: 'Panadería', price: 15, stock: 3),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: SalesScreen(
          products: products,
          sales: InMemorySaleRepository(products),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sale-product')));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Pan').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('sale-quantity')), '2');
    await tester.tap(find.text('Añadir a la venta'));
    await tester.pumpAndSettle();
    expect(find.text('Pan · 2 uds.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('sale-quantity')), '2');
    await tester.tap(find.text('Añadir a la venta'));
    await tester.pumpAndSettle();
    expect(
      find.text('No hay existencias suficientes para añadir esa cantidad.'),
      findsOneWidget,
    );
    expect(find.text('Pan · 2 uds.'), findsOneWidget);
  });
}
