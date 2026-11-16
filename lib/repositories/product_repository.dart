import '../data/database_helper.dart';
import '../models/product.dart';
import '../utils/normalize.dart';

/// Contrato compartido por la lista temporal y el almacenamiento SQLite.
abstract class ProductRepository {
  Future<List<Product>> getAll({String query = ''});
  Future<Product?> findById(int id);
  Future<Product> add(Product product);
  Future<bool> update(Product product);
  Future<bool> delete(int id);
  Future<List<String>> getCategories();
  Future<void> addCategory(String name);
}

class SqliteProductRepository implements ProductRepository {
  SqliteProductRepository(this.helper);
  final DatabaseHelper helper;

  @override
  Future<List<String>> getCategories() async {
    final db = await helper.database;
    final rows = await db.rawQuery(
      'SELECT name FROM categories UNION SELECT category AS name FROM products ORDER BY name COLLATE NOCASE',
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
  Future<List<Product>> getAll({String query = ''}) async {
    final db = await helper.database;
    final rows = await db.query('products', orderBy: 'id ASC');
    return rows
        .map(Product.fromMap)
        .where(
          (p) =>
              normalize('${p.name} ${p.category}').contains(normalize(query)),
        )
        .toList();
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
    return rows.isEmpty ? null : Product.fromMap(rows.first);
  }

  @override
  Future<Product> add(Product product) async {
    if (product.id != null) throw ArgumentError('El producto ya tiene id.');
    final db = await helper.database;
    return product.withId(await db.insert('products', product.toMap()));
  }

  @override
  Future<bool> update(Product product) async {
    if (product.id == null) throw ArgumentError('Falta el id del producto.');
    final db = await helper.database;
    return await db.update(
          'products',
          product.toMap(),
          where: 'id = ?',
          whereArgs: [product.id],
        ) ==
        1;
  }

  @override
  Future<bool> delete(int id) async {
    final db = await helper.database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]) == 1;
  }
}

/// Implementación temporal para el primer encuentro y las pruebas de interfaz.
class InMemoryProductRepository implements ProductRepository {
  final List<Product> _products = [];
  int _nextId = 1;

  final Set<String> _categories = {};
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

  @override
  Future<Product> add(Product product) async {
    if (product.id != null) throw ArgumentError('El producto ya tiene id.');
    final saved = product.withId(_nextId++);
    _products.add(saved);
    return saved;
  }

  @override
  Future<bool> update(Product product) async {
    if (product.id == null) throw ArgumentError('Falta el id del producto.');
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index < 0) return false;
    _products[index] = product;
    return true;
  }

  @override
  Future<bool> delete(int id) async {
    final before = _products.length;
    _products.removeWhere((p) => p.id == id);
    return _products.length != before;
  }
}
