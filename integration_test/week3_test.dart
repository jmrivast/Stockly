import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';
import 'package:stockly_v2/data/database_helper.dart';
import 'package:stockly_v2/repositories/product_repository.dart';
import 'package:stockly_v2/stockly_app.dart';

// Ejecutar con --no-uninstall para conservar la instalación y sus datos.
// Base exclusiva de auditoría; nunca se abre ni se borra stockly.db.
const phase = String.fromEnvironment('AUDIT_PHASE', defaultValue: 'all');
const productName = 'Producto auditoría semana 3';

Future<void> tapText(WidgetTester tester, String value) async {
  final target = find.text(value);
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> openInventory(
  WidgetTester tester,
  ProductRepository repository,
) async {
  await tester.pumpWidget(MyApp(repository: repository));
  await tester.pumpAndSettle();
  await tapText(tester, 'Ingresar');
  await tester.enterText(find.byKey(const Key('email')), 'demo@stockly.com');
  await tester.enterText(find.byKey(const Key('password')), 'ejemplo');
  await tapText(tester, 'Iniciar sesión');
  await tapText(tester, 'Gestionar productos');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  if (phase != 'reopen') {
    testWidgets(
      'SQLite Android: agregar, buscar, filtrar, editar y actualizar panel',
      (tester) async {
        final file = path.join(
          await getDatabasesPath(),
          'stockly_week3_audit.db',
        );
        await deleteDatabase(file);
        final helper = DatabaseHelper(databasePath: file);
        addTearDown(helper.close);
        final repository = SqliteProductRepository(helper);
        await openInventory(tester, repository);
        await tapText(tester, 'Agregar producto');
        await tapText(tester, 'Guardar producto');
        expect(find.text('Introduce un nombre.'), findsOneWidget);
        for (final field in {
          'name': productName,
          'category': 'Auditoría',
          'price': '12,50',
          'stock': '2',
        }.entries) {
          await tester.enterText(
            find.byKey(Key('product-${field.key}')),
            field.value,
          );
        }
        await tapText(tester, 'Guardar producto');
        expect(find.text('Producto agregado.'), findsOneWidget);
        await tester.enterText(find.byKey(const Key('search')), 'AUDITORIA');
        await tester.pumpAndSettle();
        await tapText(tester, 'Auditoría');
        expect(find.text(productName), findsOneWidget);
        await tapText(tester, 'Ver detalle de $productName');
        expect(find.text('Stock bajo'), findsOneWidget);
        await tapText(tester, 'Editar producto');
        await tester.enterText(find.byKey(const Key('product-stock')), '20');
        await tapText(tester, 'Guardar producto');
        expect(find.text('20 unidades'), findsOneWidget);
        expect(find.text('Disponible'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('20 unidades'), findsOneWidget);
        await tapText(tester, 'Panel general');
        expect(
          find.text('Todos los productos tienen existencias suficientes.'),
          findsOneWidget,
        );
        final saved = (await repository.getAll()).single;
        expect(saved.price, 12.5);
        expect(saved.stock, 20);
        await tester.pumpWidget(const SizedBox.shrink());
        // El registro permanece para verificarlo después de reiniciar el proceso.
      },
    );
  }

  if (phase != 'write') {
    testWidgets('SQLite Android: reabrir, confirmar persistencia y eliminar', (
      tester,
    ) async {
      final file = path.join(
        await getDatabasesPath(),
        'stockly_week3_audit.db',
      );
      final helper = DatabaseHelper(databasePath: file);
      final repository = SqliteProductRepository(helper);
      addTearDown(() async {
        await helper.close();
        await deleteDatabase(file);
      });
      final saved = (await repository.getAll()).single;
      expect(saved.name, productName);
      expect(saved.stock, 20);
      expect(saved.price, 12.5);
      await openInventory(tester, repository);
      expect(find.text(productName), findsOneWidget);
      await tapText(tester, 'Eliminar $productName');
      await tapText(tester, 'Cancelar');
      expect(await repository.getAll(), hasLength(1));
      await tapText(tester, 'Eliminar $productName');
      await tapText(tester, 'Eliminar');
      expect(find.text('Producto eliminado.'), findsOneWidget);
      expect(await repository.getAll(), isEmpty);
      expect(find.text('No encontramos productos'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
