import 'dart:io';

import 'package:sqflite/sqflite.dart';

import '../repositories/firestore_product_repository.dart';
import '../repositories/product_repository.dart';
import '../repositories/sale_repository.dart';
import '../services/product_image_service.dart';
import '../utils/normalize.dart';
import 'database_helper.dart';
import 'user_repository.dart';

/// Copia una sola vez SQLite a Firestore. El archivo local nunca se borra.
Future<void> migrateLocalInventory(FirestoreProductRepository remote) async {
  final file = userDatabasePath(await getDatabasesPath(), remote.uid);
  if (!await File(file).exists()) return;
  final marker = remote.user.collection('meta').doc('sqliteMigration');
  final state = await marker.get();
  if (state.data()?['status'] == 'complete') return;
  if (!state.exists && (await remote.products.limit(1).get()).docs.isNotEmpty) {
    throw StateError(
      'Ya hay datos remotos. La importación local necesita revisión para evitar sobrescribirlos.',
    );
  }
  if (!state.exists) await marker.set({'status': 'importing'});

  final helper = DatabaseHelper(databasePath: file);
  try {
    final local = SqliteProductRepository(helper);
    final products = await local.getAll();
    final categories = await local.getCategories();
    final sales = await SqliteSaleRepository(helper).getSales();
    var maxProductId = 0;
    var maxSaleId = 0;
    for (final product in products) {
      maxProductId = product.id! > maxProductId ? product.id! : maxProductId;
      var imagePath = product.imagePath;
      if (imagePath != null &&
          !imagePath.startsWith('users/') &&
          await File(imagePath).exists()) {
        imagePath = await uploadUserImage(remote.uid, File(imagePath));
      }
      final data = remote.toDocument(product);
      data['image_path'] = imagePath;
      await remote.products.doc('${product.id}').set(data);
    }
    for (final category in categories) {
      await remote.categories.doc(Uri.encodeComponent(normalize(category))).set(
        {'name': category},
      );
    }
    for (final sale in sales) {
      maxSaleId = sale.id > maxSaleId ? sale.id : maxSaleId;
      await remote.user.collection('sales').doc('${sale.id}').set({
        'created_at': sale.date.toUtc().toIso8601String(),
        'total_cents': sale.totalCents,
        'lines': [
          for (final line in sale.lines)
            {
              'product_name': line.productName,
              'quantity': line.quantity,
              'sale_type': line.type.name,
              'unit_price': line.unitPrice,
              'subtotal_cents': line.subtotalCents,
              'variant_label': line.variantLabel,
            },
        ],
      });
    }
    await remote.counters.set({'productId': maxProductId, 'saleId': maxSaleId});
    await marker.set({
      'status': 'complete',
      'completedAt': DateTime.now().toUtc().toIso8601String(),
    });
  } finally {
    await helper.close();
  }
}
