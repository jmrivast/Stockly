import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:stockly_v2/data/database_helper.dart';
import 'package:stockly_v2/models/product.dart';
import 'package:stockly_v2/models/sale.dart';
import 'package:stockly_v2/repositories/product_repository.dart';
import 'package:stockly_v2/repositories/sale_repository.dart';

void main() {
  sqfliteFfiInit();

  test('Una venta descuenta stock y conserva historial al reabrir', () async {
    final directory = await Directory.systemTemp.createTemp('stockly_sales_');
    addTearDown(() => directory.delete(recursive: true));
    final file = path.join(directory.path, 'inventory.db');
    final first = DatabaseHelper(
      factory: databaseFactoryFfi,
      databasePath: file,
    );
    final products = SqliteProductRepository(first);
    final saved = await products.add(
      Product(name: 'Pan', category: 'Comida', price: 12.5, stock: 5),
    );
    final sales = SqliteSaleRepository(first);
    final sale = await sales.registerSale([
      SaleItemInput(productId: saved.id!, quantity: 2),
    ]);
    expect(sale.totalCents, 2500);
    expect((await products.findById(saved.id!))!.stock, 3);
    await first.close();

    final reopened = DatabaseHelper(
      factory: databaseFactoryFfi,
      databasePath: file,
    );
    addTearDown(reopened.close);
    expect(
      (await SqliteProductRepository(reopened).findById(saved.id!))!.stock,
      3,
    );
    expect(
      (await SqliteSaleRepository(
        reopened,
      ).getSales()).single.lines.single.quantity,
      2,
    );
  });

  test('Venta con líneas repetidas no permite sobreventa ni registra venta parcial', () async {
    final helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    addTearDown(helper.close);
    final products = SqliteProductRepository(helper);
    final saved = await products.add(
      Product(name: 'Queso', category: 'Comida', price: 10, stock: 3),
    );
    final sales = SqliteSaleRepository(helper);
    await expectLater(
      sales.registerSale([
        SaleItemInput(productId: saved.id!, quantity: 2),
        SaleItemInput(productId: saved.id!, quantity: 2),
      ]),
      throwsStateError,
    );
    expect((await products.findById(saved.id!))!.stock, 3);
    expect(await sales.getSales(), isEmpty);
  });
}
