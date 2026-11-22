import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

/// Esquema 3: amplía el inventario anterior sin borrar productos ni categorías.
class DatabaseHelper {
  DatabaseHelper({DatabaseFactory? factory, this.databasePath})
    : _factory = factory ?? databaseFactory;

  final DatabaseFactory _factory;
  final String? databasePath;
  Future<Database>? _opening;

  Future<Database> get database => _opening ??= _open();

  Future<Database> _open() async {
    try {
      final file =
          databasePath ??
          path.join(await _factory.getDatabasesPath(), 'stockly.db');
      return await _factory.openDatabase(
        file,
        options: OpenDatabaseOptions(
          version: 3,
          onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
          onCreate: (db, version) async {
            await db.execute('''CREATE TABLE products (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL CHECK(length(trim(name)) > 0),
            category TEXT NOT NULL CHECK(length(trim(category)) > 0),
            price REAL NOT NULL CHECK(price >= 0),
            stock INTEGER NOT NULL CHECK(stock >= 0),
            minimum INTEGER NOT NULL DEFAULT 5 CHECK(minimum >= 0)
          )''');
            await _createCategories(db);
            await _upgradeTo3(db);
          },
          onUpgrade: (db, oldVersion, newVersion) async {
            if (oldVersion < 2) await _createCategories(db);
            if (oldVersion < 3) await _upgradeTo3(db);
          },
        ),
      );
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  static Future<void> _createCategories(DatabaseExecutor db) async {
    await db.execute('''CREATE TABLE categories (
      name TEXT PRIMARY KEY COLLATE NOCASE NOT NULL
      CHECK(length(trim(name)) > 0)
    )''');
    await db.execute('''INSERT OR IGNORE INTO categories(name)
      SELECT DISTINCT trim(category) FROM products''');
  }

  static Future<void> _upgradeTo3(DatabaseExecutor db) async {
    await db.execute(
      "ALTER TABLE products ADD COLUMN sale_type TEXT NOT NULL DEFAULT 'unit'",
    );
    await db.execute(
      "ALTER TABLE products ADD COLUMN weight_unit TEXT NOT NULL DEFAULT 'lb'",
    );
    await db.execute('ALTER TABLE products ADD COLUMN image_path TEXT');
    await db.execute('''CREATE TABLE product_variants (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      product_id INTEGER NOT NULL REFERENCES products(id) ON DELETE CASCADE,
      label TEXT NOT NULL CHECK(length(trim(label)) > 0),
      stock INTEGER NOT NULL CHECK(stock >= 0),
      UNIQUE(product_id, label COLLATE NOCASE)
    )''');
    await db.execute('''CREATE TABLE sales (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      created_at TEXT NOT NULL,
      total_cents INTEGER NOT NULL CHECK(total_cents >= 0)
    )''');
    await db.execute('''CREATE TABLE sale_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      sale_id INTEGER NOT NULL REFERENCES sales(id) ON DELETE CASCADE,
      product_id INTEGER REFERENCES products(id) ON DELETE SET NULL,
      product_name TEXT NOT NULL,
      sale_type TEXT NOT NULL,
      variant_label TEXT,
      quantity INTEGER NOT NULL CHECK(quantity > 0),
      unit_price REAL NOT NULL,
      subtotal_cents INTEGER NOT NULL
    )''');
    await db.execute('CREATE INDEX idx_sale_items_sale ON sale_items(sale_id)');
    await db.execute(
      'CREATE INDEX idx_variants_product ON product_variants(product_id)',
    );
  }

  Future<void> close() async {
    final opening = _opening;
    if (opening != null) await (await opening).close();
    _opening = null;
  }
}
