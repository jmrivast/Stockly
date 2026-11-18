import 'package:stockly_v2/models/product.dart';

import 'test_repository.dart';
import 'test_auth_service.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockly_v2/stockly_app.dart';

Future<void> demo(WidgetTester tester) async {
  final auth = TestAuthService();
  addTearDown(auth.dispose);
  await tester.pumpWidget(
    MyApp(repository: await demoRepository(), authService: auth),
  );
  await tester.tap(find.text('Ingresar'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('email')), 'demo@stockly.com');
  await tester.enterText(find.byKey(const Key('password')), 'ejemplo');
  await tester.ensureVisible(find.text('Iniciar sesión'));
  await tester.tap(find.text('Iniciar sesión'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Flujo de demostración, búsqueda y estado vacío', (tester) async {
    await demo(tester);
    expect(find.text('Panel general'), findsOneWidget);
    await tester.ensureVisible(find.text('Gestionar productos'));
    await tester.tap(find.text('Gestionar productos'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('search')), 'cafe');
    await tester.pumpAndSettle();
    expect(find.text('Café molido'), findsOneWidget);
    expect(find.text('Arroz premium'), findsNothing);
    await tester.enterText(find.byKey(const Key('search')), 'inexistente');
    await tester.pumpAndSettle();
    expect(find.text('No encontramos productos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Acceso valida campos y permite mostrar contraseña', (
    tester,
  ) async {
    final auth = TestAuthService();
    addTearDown(auth.dispose);
    await tester.pumpWidget(
      MyApp(repository: await demoRepository(), authService: auth),
    );
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Iniciar sesión'));
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Introduce un correo válido.'), findsOneWidget);
    expect(auth.lastEmail, isNull);
    await tester.enterText(find.byKey(const Key('email')), 'demo@stockly.com');
    await tester.enterText(find.byKey(const Key('password')), 'ejemplo');
    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.pump();
    expect(
      tester.widget<TextFormField>(find.byKey(const Key('password'))),
      isNotNull,
    );
    await tester.ensureVisible(find.text('Iniciar sesión'));
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Panel general'), findsOneWidget);
    expect(auth.lastEmail, 'demo@stockly.com');
    expect(auth.lastPassword, 'ejemplo');
    expect(auth.isSignedIn, isTrue);
  });
  testWidgets('Acceso fallido muestra el error y permite reintentar', (
    tester,
  ) async {
    final auth = TestAuthService()
      ..signInError = FirebaseAuthException(code: 'invalid-credential');
    addTearDown(auth.dispose);
    await tester.pumpWidget(
      MyApp(repository: await demoRepository(), authService: auth),
    );
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('email')), 'demo@stockly.com');
    await tester.enterText(find.byKey(const Key('password')), 'ejemplo');
    await tester.ensureVisible(find.text('Iniciar sesión'));
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Correo o contraseña incorrectos.'), findsOneWidget);
    expect(find.text('Panel general'), findsNothing);
    expect(auth.isSignedIn, isFalse);

    auth.signInError = null;
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Panel general'), findsOneWidget);
    expect(auth.isSignedIn, isTrue);

    await tester.tap(find.byKey(const Key('sign-out')));
    await tester.pumpAndSettle();
    expect(auth.isSignedIn, isFalse);
    expect(find.text('Acceso al sistema'), findsOneWidget);
    expect(find.text('Panel general'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Categorías se seleccionan y deseleccionan independientemente', (
    tester,
  ) async {
    await demo(tester);
    await tester.ensureVisible(find.text('Gestionar productos'));
    await tester.tap(find.text('Gestionar productos'));
    await tester.pumpAndSettle();
    final drinks = find.widgetWithText(FilterChip, 'Bebidas');
    final food = find.widgetWithText(FilterChip, 'Alimentos');
    final all = find.widgetWithText(FilterChip, 'Todas las categorías');
    await tester.tap(drinks);
    await tester.pumpAndSettle();
    expect(find.text('Agua mineral'), findsOneWidget);
    expect(find.text('Arroz premium'), findsNothing);
    await tester.tap(food);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(drinks).selected, isTrue);
    expect(tester.widget<FilterChip>(food).selected, isTrue);
    expect(tester.widget<FilterChip>(all).selected, isFalse);
    expect(find.text('Agua mineral'), findsOneWidget);
    expect(find.text('Arroz premium'), findsOneWidget);
    expect(
      find.text('4 productos encontrados · 2 con stock bajo'),
      findsOneWidget,
    );

    await tester.tap(drinks);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(drinks).selected, isFalse);
    expect(tester.widget<FilterChip>(food).selected, isTrue);
    expect(find.text('Agua mineral'), findsNothing);
    expect(find.text('Arroz premium'), findsOneWidget);
    await tester.tap(food);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(all).selected, isTrue);
    expect(find.text('Agua mineral'), findsOneWidget);
    expect(find.byKey(const Key('clear-product-filters')), findsNothing);

    await tester.tap(drinks);
    await tester.tap(food);
    await tester.enterText(find.byKey(const Key('search')), 'cafe');
    await tester.pumpAndSettle();
    expect(find.text('Café molido'), findsOneWidget);
    expect(find.text('Agua mineral'), findsNothing);
    await tester.tap(find.byKey(const Key('clear-product-filters')));
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(all).selected, isTrue);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('search')))
          .controller!
          .text,
      isEmpty,
    );
    expect(find.text('Agua mineral'), findsOneWidget);
    expect(find.text('Arroz premium'), findsOneWidget);
  });
  for (final size in [
    const Size(320, 568),
    const Size(390, 844),
    const Size(768, 1024),
  ]) {
    testWidgets('Interfaz adaptable $size con texto ampliado', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'Inter'),
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(1.5),
            ),
            child: ProductsScreen(repository: await demoRepository()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.drag(
        find.byWidgetPredicate(
          (widget) =>
              widget is SingleChildScrollView &&
              widget.scrollDirection == Axis.vertical,
        ),
        const Offset(0, -900),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'Inter'),
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(1.5),
            ),
            child: DashboardScreen(repository: await demoRepository()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Categorías'), findsOneWidget);
      final grid = find.byKey(const Key('dashboard-grid'));
      final cards = find.descendant(of: grid, matching: find.byType(Container));
      expect(cards, findsNWidgets(4));
      for (final element in cards.evaluate()) {
        final box = element.renderObject! as RenderBox;
        expect(box.size.height, lessThan(180));
      }
    });
  }
  test('El mínimo de stock es inclusivo', () {
    expect(
      Product(name: 'Prueba', category: 'General', stock: 5, price: 1).lowStock,
      isTrue,
    );
    expect(
      Product(name: 'Prueba', category: 'General', stock: 6, price: 1).lowStock,
      isFalse,
    );
  });
}
