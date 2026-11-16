import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockly_v2/views/product_filter_summary.dart';

void main() {
  testWidgets('Resumen muestra productos y limpia filtros', (tester) async {
    var cleared = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProductFilterSummary(
            visibleCount: 4,
            lowStockCount: 2,
            hasActiveFilters: true,
            onClear: () => cleared = true,
          ),
        ),
      ),
    );

    expect(
      find.text('4 productos encontrados · 2 con stock bajo'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('clear-product-filters')));

    expect(cleared, isTrue);
  });
}
