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
          version: 1,
          onCreate: (db, version) => db.execute('''
          CREATE TABLE products (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL CHECK(length(trim(name)) > 0),
            category TEXT NOT NULL CHECK(length(trim(category)) > 0),
            price REAL NOT NULL CHECK(price >= 0),
            stock INTEGER NOT NULL CHECK(stock >= 0),
            minimum INTEGER NOT NULL DEFAULT 5 CHECK(minimum >= 0)
          )
        '''),
        ),
      );
    } catch (_) {
      _opening = null; // Permite reintentar si la apertura falla.
      rethrow;
    }
  }

  /// Llamar al terminar de usar el repositorio, nunca durante una operación.
  Future<void> close() async {
    final opening = _opening;
    if (opening != null) await (await opening).close();
    _opening = null;
  }
}
