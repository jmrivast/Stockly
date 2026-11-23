import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import 'database_helper.dart';
import '../repositories/product_repository.dart';
import '../repositories/firestore_product_repository.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'user_migration.dart';
import '../config/remote_data_config.dart';

/// Cada cuenta utiliza su propio archivo local. El inventario anterior permanece intacto.
String userDatabasePath(String directory, String uid) {
  if (uid.isEmpty) throw ArgumentError('Falta el identificador de usuario.');
  // Firebase UID es opaco; esta codificación evita caracteres de ruta.
  final safeId = Uri.encodeComponent(uid);
  return path.join(directory, 'stockly_$safeId.db');
}

Future<ProductRepository> repositoryForUser(String uid) async {
  if (!remoteDataEnabled) {
    final directory = await getDatabasesPath();
    return SqliteProductRepository(
      DatabaseHelper(databasePath: userDatabasePath(directory, uid)),
    );
  }
  final remote = FirestoreProductRepository(FirebaseFirestore.instance, uid);
  await migrateLocalInventory(remote);
  return remote;
}
