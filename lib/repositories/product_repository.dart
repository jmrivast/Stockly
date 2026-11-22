import 'package:sqflite/sqflite.dart';

import '../data/database_helper.dart';
import '../models/product.dart';
import '../models/product_variant.dart';
import '../utils/normalize.dart';

abstract class ProductRepository {
  Future<List<Product>> getAll({String query = ''});
  Future<Product?> findById(int id);
  Future<Product> add(Product product);
  Future<bool> update(Product product);
  Future<bool> delete(int id);
  Future<List<String>> getCategories();
  Future<void> addCategory(String name);
  Future<void> deleteCategory(String name);
}

void validateVariants(Product product) {
  if (product.saleType != SaleType.size) return;
  if (product.variants.isEmpty) {
    throw ArgumentError('Agrega al menos una talla.');
  }
  final seen = <String>{};
  for (final variant in product.variants) {
    final label = variant.label.trim().toLowerCase();
    if (label.isEmpty || variant.stock < 0 || !seen.add(label)) {
      throw ArgumentError(
        'Las tallas deben tener nombre único y stock válido.',
      );
    }
  }
  if (product.stock != product.variants.fold<int>(0, (n, v) => n + v.stock)) {
    throw ArgumentError('El stock debe coincidir con la suma de las tallas.');
  }
}

class SqliteProductRepository implements ProductRepository {
  SqliteProductRepository(this.helper);
  final DatabaseHelper helper;

  Future<Product> _load(DatabaseExecutor db, Map<String, Object?> row) async {
    final variants = await db.query(
      'product_variants',
      where: 'product_id = ?',
      whereArgs: [row['id']],
      orderBy: 'id ASC',
    );
    return Product.fromMap(
      row,
      variants: variants.map(ProductVariant.fromMap).toList(),
    );
  }

  @override
  Future<List<String>> getCategories() async {
    final db = await helper.database;
    final rows = await db.rawQuery(
      '''SELECT name FROM categories
      UNION SELECT category AS name FROM products ORDER BY name COLLATE NOCASE''',
    );
    return rows.map((row) => row['name'] as String).toList();
  }

  @override
  Future<void> addCategory(String name) async {
    name = name.trim();
    if (name.isEmpty) throw ArgumentError('Introduce un nombre.');
    if ((await getCategories()).any((c) => normalize(c) == normalize(name))) {
      throw ArgumentError('Esta categoría ya existe.');
    }
    await (await helper.database).insert('categories', {'name': name});
  }

  @override
  Future<void> deleteCategory(String name) async {
    name = name.trim();
    if (name.isEmpty) throw ArgumentError('Selecciona una categoría.');
    final db = await helper.database;
    await db.transaction((txn) async {
      final assigned = await txn.rawQuery(
        'SELECT 1 FROM products WHERE category = ? COLLATE NOCASE LIMIT 1',
        [name],
      );
      if (assigned.isNotEmpty) {
        throw StateError(
          'Esta categoría tiene productos. Cámbialos de categoría antes de eliminarla.',
        );
      }
      final removed = await txn.delete(
        'categories',
        where: 'name = ? COLLATE NOCASE',
        whereArgs: [name],
      );
      if (removed == 0) throw StateError('La categoría ya no existe.');
    });
  }

  @override
  Future<List<Product>> getAll({String query = ''}) async {
    final db = await helper.database;
    final rows = await db.query('products', orderBy: 'id ASC');
    final products = <Product>[];
    for (final row in rows) {
      final product = await _load(db, row);
      if (normalize('${product.name} ${product.category}')
          .contains(normalize(query))) {
        products.add(product);
      }
    }
    return products;
  }

  @override
  Future<Product?> findById(int id) async {
    final db = await helper.database;
    final rows = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : _load(db, rows.single);
  }

  Future<void> _replaceVariants(
    Transaction txn,
    Product product,
    int id,
  ) async {
    await txn.delete(
      'product_variants',
      where: 'product_id = ?',
      whereArgs: [id],
    );
    if (product.saleType != SaleType.size) return;
    for (final variant in product.variants) {
      final data = variant.toMap(id)..remove('id');
      await txn.insert('product_variants', data);
    }
  }

  @override
  Future<Product> add(Product product) async {
    if (product.id != null) throw ArgumentError('El producto ya tiene id.');
    validateVariants(product);
    final db = await helper.database;
    final id = await db.transaction((txn) async {
      final id = await txn.insert('products', product.toMap());
      await _replaceVariants(txn, product, id);
      return id;
    });
    return (await findById(id))!;
  }

  @override
  Future<bool> update(Product product) async {
    if (product.id == null) throw ArgumentError('Falta el id del producto.');
    validateVariants(product);
    final db = await helper.database;
    return db.transaction((txn) async {
      final updated = await txn.update(
        'products',
        product.toMap(),
        where: 'id = ?',
        whereArgs: [product.id],
      );
      if (updated != 1) return false;
      await _replaceVariants(txn, product, product.id!);
      return true;
    });
  }

  @override
  Future<bool> delete(int id) async {
    final db = await helper.database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]) == 1;
  }
}

/// Repositorio temporal para pruebas y demostraciones, sin base externa.
class InMemoryProductRepository implements ProductRepository {
  final List<Product> _products = [];
  final Set<String> _categories = {};
  int _nextId = 1;
  int _nextVariantId = 1;

  @override
  Future<List<String>> getCategories() async =>
      ({..._categories, ..._products.map((p) => p.category)}.toList()..sort());

  @override
  Future<void> addCategory(String name) async {
    name = name.trim();
    if (name.isEmpty) throw ArgumentError('Introduce un nombre.');
    if ((await getCategories()).any((c) => normalize(c) == normalize(name))) {
      throw ArgumentError('Esta categoría ya existe.');
    }
    _categories.add(name);
  }

  @override
  Future<void> deleteCategory(String name) async {
    name = name.trim();
    if (name.isEmpty) throw ArgumentError('Selecciona una categoría.');
    if (_products.any(
      (product) => normalize(product.category) == normalize(name),
    )) {
      throw StateError(
        'Esta categoría tiene productos. Cámbialos de categoría antes de eliminarla.',
      );
    }
    final saved = _categories
        .where((value) => normalize(value) == normalize(name))
        .toList();
    if (saved.isEmpty) throw StateError('La categoría ya no existe.');
    _categories.remove(saved.single);
  }

  @override
  Future<List<Product>> getAll({String query = ''}) async => _products
      .where(
        (p) => normalize('${p.name} ${p.category}').contains(normalize(query)),
      )
      .toList();

  @override
  Future<Product?> findById(int id) async {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  Product _persistVariants(Product product) => product.copyWith(
    variants: product.saleType == SaleType.size
        ? [
            for (final v in product.variants)
              v.id == null ? v.withId(_nextVariantId++) : v,
          ]
        : const [],
  );

  @override
  Future<Product> add(Product product) async {
    if (product.id != null) throw ArgumentError('El producto ya tiene id.');
    validateVariants(product);
    final saved = _persistVariants(product.withId(_nextId++));
    _products.add(saved);
    return saved;
  }

  @override
  Future<bool> update(Product product) async {
    if (product.id == null) throw ArgumentError('Falta el id del producto.');
    validateVariants(product);
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index < 0) return false;
    _products[index] = _persistVariants(product);
    return true;
  }

  @override
  Future<bool> delete(int id) async {
    final before = _products.length;
    _products.removeWhere((p) => p.id == id);
    return _products.length != before;
  }
}
