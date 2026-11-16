import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

/// Abre una única conexión; la ruta y el factory se inyectan para las pruebas.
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
          version: 2,
          onUpgrade: (db, old, next) async {
            if (old < 2) await _createCategories(db);
          },
          onCreate: (db, version) async {
            await db.execute('''

          CREATE TABLE products (

            id INTEGER PRIMARY KEY AUTOINCREMENT,

            name TEXT NOT NULL CHECK(length(trim(name)) > 0),

            category TEXT NOT NULL CHECK(length(trim(category)) > 0),

            price REAL NOT NULL CHECK(price >= 0),

            stock INTEGER NOT NULL CHECK(stock >= 0),

            minimum INTEGER NOT NULL DEFAULT 5 CHECK(minimum >= 0)

          )

        ''');
            await _createCategories(db);
          },
        ),
      );
    } catch (_) {
      _opening = null; // Permite reintentar si la apertura falla.
      rethrow;
    }
  }

  // Conserva las categorías existentes al actualizar una instalación.
  static Future<void> _createCategories(Database db) async {
    await db.execute(
      'CREATE TABLE categories (name TEXT PRIMARY KEY COLLATE NOCASE NOT NULL CHECK(length(trim(name)) > 0))',
    );
    await db.execute(
      'INSERT OR IGNORE INTO categories(name) SELECT DISTINCT trim(category) FROM products',
    );
  }

  /// Llamar al terminar de usar el repositorio, nunca durante una operación.
  Future<void> close() async {
    final opening = _opening;
    if (opening != null) await (await opening).close();
    _opening = null;
  }
}
