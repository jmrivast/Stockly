import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockly_v2/config/app_config.dart';
import 'package:stockly_v2/models/product.dart';
import 'package:stockly_v2/repositories/product_repository.dart';
import 'package:stockly_v2/views/product_photo_picker.dart';
import 'package:stockly_v2/views/products_screen.dart';

double contrast(Color first, Color second) {
  final a = first.computeLuminance();
  final b = second.computeLuminance();
  return (a > b ? a + 0.05 : b + 0.05) / (a > b ? b + 0.05 : a + 0.05);
}

void main() {
  testWidgets('Menú y nombre largo siguen legibles en pantalla estrecha', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = InMemoryProductRepository();
    await repo.add(
      Product(
        name: 'Croissant de mantequilla artesanal',
        category: 'Panadería',
        price: 75,
        stock: 3,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: ProductsScreen(repository: repo),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final name = find.text('Croissant de mantequilla artesanal');
    await tester.ensureVisible(name);
    expect(name, findsOneWidget);
    expect(tester.takeException(), isNull);
    final menu = find.byTooltip(
      'Opciones de Croissant de mantequilla artesanal',
    );
    expect(
      tester.getCenter(find.byType(ProductPhoto)).dy,
      closeTo(tester.getCenter(menu).dy, 1),
    );

    await tester.tap(menu);
    await tester.pumpAndSettle();
    expect(find.text('Detalles'), findsOneWidget);
    expect(find.text('Editar'), findsOneWidget);
    expect(find.text('Eliminar'), findsOneWidget);
  });

  testWidgets('La alerta conserva contraste en ambos temas', (tester) async {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(useMaterial3: true, brightness: brightness),
          home: Builder(
            builder: (context) {
              expect(
                contrast(appWarning(context), appWarningSurface(context)),
                greaterThanOrEqualTo(4.5),
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
    }
  });
}
