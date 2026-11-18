import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:stockly_v2/data/database_helper.dart';
import 'package:stockly_v2/models/product.dart';
import 'package:stockly_v2/repositories/product_repository.dart';
import 'package:path/path.dart' as path;
import 'package:stockly_v2/data/user_repository.dart';

void main() {
  sqfliteFfiInit();

  test('Productos de una cuenta no aparecen en otra y persisten', () async {
    final directory = await Directory.systemTemp.createTemp('stockly_users_');
    addTearDown(() => directory.delete(recursive: true));
    DatabaseHelper helper(String uid) => DatabaseHelper(
      factory: databaseFactoryFfi,
      databasePath: userDatabasePath(directory.path, uid),
    );
    final first = helper('first');
    final firstRepo = SqliteProductRepository(first);
    await firstRepo.add(
      Product(name: 'Pan', category: 'Comida', price: 10, stock: 2),
    );
    await first.close();

    final second = helper('second');
    final secondRepo = SqliteProductRepository(second);
    expect(await secondRepo.getAll(), isEmpty);
    await second.close();

    final reopened = helper('first');
    expect(
      (await SqliteProductRepository(reopened).getAll()).single.name,
      'Pan',
    );
    await reopened.close();
  });

  test(
    'Cuentas distintas usan archivos distintos sin tocar la base anterior',
    () {
      final directory = path.join('private', 'databases');
      final first = userDatabasePath(directory, 'user-a');
      final second = userDatabasePath(directory, 'user-b');
      expect(first, isNot(second));
      expect(first, isNot(path.join(directory, 'stockly.db')));
      expect(second, isNot(path.join(directory, 'stockly.db')));
      expect(userDatabasePath(directory, 'user-a'), first);
      expect(() => userDatabasePath(directory, ''), throwsArgumentError);
    },
  );
}
