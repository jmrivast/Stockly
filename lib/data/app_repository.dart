import 'database_helper.dart';
import '../repositories/product_repository.dart';

// Una conexión compartida durante la vida de la aplicación.
final appProductRepository = SqliteProductRepository(DatabaseHelper());
