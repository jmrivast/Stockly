import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:stockly_v2/data/database_helper.dart';
import 'package:stockly_v2/models/product.dart';
import 'package:stockly_v2/repositories/product_repository.dart';

Product sample({int? id, String name = 'Café', int stock = 4}) => Product(
  id: id,
  name: name,
  category: 'Alimentos',
  price: 12.50,
  stock: stock,
);

void main() {
  sqfliteFfiInit();
  test('Migración conserva productos y categorías al reabrir', () async {
    final directory = await Directory.systemTemp.createTemp(
      'stockly_migration_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = path.join(directory.path, 'old.db');
    final old = await databaseFactoryFfi.openDatabase(
      file,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE products (id INTEGER PRIMARY KEY, name TEXT, category TEXT, price REAL, stock INTEGER, minimum INTEGER)',
          );
          await db.insert('products', sample(id: 1).toMap());
        },
      ),
    );
    await old.close();
    final helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      databasePath: file,
    );
    addTearDown(helper.close);
    final repo = SqliteProductRepository(helper);
    expect(await repo.getCategories(), ['Alimentos']);
    expect((await repo.findById(1))!.stock, 4);
    await repo.addCategory(' Bebidas ');
    await expectLater(repo.addCategory('bebidas'), throwsArgumentError);
    await expectLater(repo.addCategory(' '), throwsArgumentError);
    await helper.close();
    expect(await repo.getCategories(), ['Alimentos', 'Bebidas']);
    expect((await repo.findById(1))!.name, sample().name);
  });
  for (final persistent in [false, true]) {
    test('CRUD ${persistent ? 'SQLite' : 'temporal'}', () async {
      final helper = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final ProductRepository repo = persistent
          ? SqliteProductRepository(helper)
          : InMemoryProductRepository();
      addTearDown(helper.close);
      final saved = await repo.add(sample());
      expect(saved.id, isNotNull);
      expect((await repo.findById(saved.id!))!.lowStock, isTrue);
      expect(await repo.getAll(query: 'cafe'), hasLength(1));
      expect(
        await repo.update(sample(id: saved.id, name: 'Arroz', stock: 20)),
        isTrue,
      );
      expect((await repo.findById(saved.id!))!.name, 'Arroz');
      expect(await repo.getAll(query: 'cafe'), isEmpty);
      expect(await repo.update(sample(id: 999)), isFalse);
      expect(await repo.delete(saved.id!), isTrue);
      expect(await repo.delete(saved.id!), isFalse);
      expect(await repo.findById(saved.id!), isNull);
      expect(await repo.getAll(), isEmpty);
    });
  }

  test('SQLite conserva registros al cerrar y reabrir la base', () async {
    final directory = await Directory.systemTemp.createTemp('stockly_test_');
    addTearDown(() => directory.delete(recursive: true));
    final file = path.join(directory.path, 'products.db');
    final first = DatabaseHelper(
      factory: databaseFactoryFfi,
      databasePath: file,
    );
    final saved = await SqliteProductRepository(first).add(sample());
    await first.close();
    final reopened = DatabaseHelper(
      factory: databaseFactoryFfi,
      databasePath: file,
    );
    addTearDown(reopened.close);
    final repo = SqliteProductRepository(reopened);
    expect((await repo.findById(saved.id!))!.price, 12.5);
    await repo.update(sample(id: saved.id, name: 'Editado', stock: 9));
    await reopened.close();
    expect((await repo.findById(saved.id!))!.name, 'Editado');
    expect((await repo.findById(saved.id!))!.stock, 9);
    await repo.delete(saved.id!);
    await reopened.close();
    expect(await repo.getAll(), isEmpty);
  });

  test('Modelo rechaza valores inválidos y conserva sus campos', () {
    expect(() => sample(stock: -1), throwsArgumentError);
    expect(() => sample(name: '  '), throwsArgumentError);
    expect(
      () => Product(name: 'A', category: 'B', price: double.nan, stock: 0),
      throwsArgumentError,
    );
    expect(
      Product.fromMap(sample(id: 7).toMap()).toMap(),
      sample(id: 7).toMap(),
    );
  });
}
