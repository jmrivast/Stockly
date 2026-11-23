import '../data/database_helper.dart';
import '../models/product.dart';
import '../models/sale.dart';
import 'product_repository.dart';
import 'firestore_product_repository.dart';
import 'firestore_sale_repository.dart';

abstract class SaleRepository {
  Future<Sale> registerSale(List<SaleItemInput> items);
  Future<List<Sale>> getSales();
}

final _demoSales = Expando<InMemorySaleRepository>('stocklySales');

SaleRepository saleRepositoryFor(ProductRepository products) {
  if (products is FirestoreProductRepository) {
    return FirestoreSaleRepository(products);
  }
  if (products is SqliteProductRepository) {
    return SqliteSaleRepository(products.helper);
  }
  if (products is InMemoryProductRepository) {
    return _demoSales[products] ??= InMemorySaleRepository(products);
  }
  throw UnsupportedError('Implementa SaleRepository para el nuevo backend.');
}

class SqliteSaleRepository implements SaleRepository {
  SqliteSaleRepository(this.helper);
  final DatabaseHelper helper;

  @override
  Future<Sale> registerSale(List<SaleItemInput> items) async {
    if (items.isEmpty) throw ArgumentError('Selecciona algún producto.');
    final db = await helper.database;
    return db.transaction((txn) async {
      final lines = <SaleLine>[];
      final ids = <int>[];
      var totalCents = 0;
      for (final item in items) {
        if (item.quantity <= 0) throw StateError('Cantidad inválida.');
        final rows = await txn.query(
          'products',
          where: 'id = ?',
          whereArgs: [item.productId],
          limit: 1,
        );
        if (rows.isEmpty) throw StateError('El producto ya no existe.');
        final product = Product.fromMap(rows.single);
        String? size;
        if (product.saleType == SaleType.size) {
          if (item.variantId == null) throw StateError('Selecciona una talla.');
          final variants = await txn.query(
            'product_variants',
            where: 'id = ? AND product_id = ?',
            whereArgs: [item.variantId, product.id],
            limit: 1,
          );
          if (variants.isEmpty) throw StateError('La talla ya no existe.');
          size = variants.single['label'] as String;
          if (await txn.rawUpdate(
                '''UPDATE product_variants SET stock = stock - ?
              WHERE id = ? AND stock >= ?''',
                [item.quantity, item.variantId, item.quantity],
              ) !=
              1) {
            throw StateError('No hay suficientes unidades de talla $size.');
          }
        } else if (item.variantId != null) {
          throw StateError('Este producto no utiliza tallas.');
        }
        if (await txn.rawUpdate(
              '''UPDATE products SET stock = stock - ?
            WHERE id = ? AND stock >= ?''',
              [item.quantity, product.id, item.quantity],
            ) !=
            1) {
          throw StateError('Stock insuficiente de ${product.name}.');
        }
        final cents = saleSubtotalCents(product, item.quantity);
        totalCents += cents;
        ids.add(product.id!);
        lines.add(
          SaleLine(
            productName: product.name,
            quantity: item.quantity,
            type: product.saleType,
            variantLabel: size,
            unitPrice: product.price,
            subtotalCents: cents,
          ),
        );
      }
      final now = DateTime.now().toUtc();
      final id = await txn.insert('sales', {
        'created_at': now.toIso8601String(),
        'total_cents': totalCents,
      });
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        await txn.insert('sale_items', {
          'sale_id': id,
          'product_id': ids[i],
          'product_name': line.productName,
          'sale_type': line.type.name,
          'variant_label': line.variantLabel,
          'quantity': line.quantity,
          'unit_price': line.unitPrice,
          'subtotal_cents': line.subtotalCents,
        });
      }
      return Sale(id: id, date: now, totalCents: totalCents, lines: lines);
    });
  }

  @override
  Future<List<Sale>> getSales() async {
    final db = await helper.database;
    final rows = await db.query('sales', orderBy: 'id DESC');
    final result = <Sale>[];
    for (final row in rows) {
      final lines = await db.query(
        'sale_items',
        where: 'sale_id = ?',
        whereArgs: [row['id']],
        orderBy: 'id ASC',
      );
      result.add(
        Sale(
          id: row['id'] as int,
          date: DateTime.parse(row['created_at'] as String).toLocal(),
          totalCents: row['total_cents'] as int,
          lines: [
            for (final line in lines)
              SaleLine(
                productName: line['product_name'] as String,
                quantity: line['quantity'] as int,
                type: SaleType.values.byName(line['sale_type'] as String),
                variantLabel: line['variant_label'] as String?,
                unitPrice: (line['unit_price'] as num).toDouble(),
                subtotalCents: line['subtotal_cents'] as int,
              ),
          ],
        ),
      );
    }
    return result;
  }
}

class InMemorySaleRepository implements SaleRepository {
  InMemorySaleRepository(this.products);
  final InMemoryProductRepository products;
  final List<Sale> _sales = [];

  @override
  Future<Sale> registerSale(List<SaleItemInput> items) async {
    if (items.isEmpty) throw ArgumentError('Selecciona algún producto.');
    final changed = <int, Product>{};
    final original = <int, Product>{};
    final lines = <SaleLine>[];
    var total = 0;
    // La validación se hace antes de modificar el repositorio.
    for (final item in items) {
      if (item.quantity <= 0) throw StateError('Cantidad inválida.');
      final old =
          changed[item.productId] ?? await products.findById(item.productId);
      if (old == null) throw StateError('El producto no existe.');
      original.putIfAbsent(item.productId, () => old);
      if (old.stock < item.quantity) throw StateError('Stock insuficiente.');
      String? size;
      var variants = old.variants;
      if (old.saleType == SaleType.size) {
        final index = variants.indexWhere((v) => v.id == item.variantId);
        if (index == -1) throw StateError('Selecciona una talla válida.');
        final variant = variants[index];
        if (variant.stock < item.quantity) {
          throw StateError('Stock de talla insuficiente.');
        }
        size = variant.label;
        variants = [...variants];
        variants[index] = variant.copyWithStock(variant.stock - item.quantity);
      } else if (item.variantId != null) {
        throw StateError('Este producto no utiliza tallas.');
      }
      changed[item.productId] = old.copyWith(
        stock: old.stock - item.quantity,
        variants: variants,
      );
      final cents = saleSubtotalCents(old, item.quantity);
      total += cents;
      lines.add(
        SaleLine(
          productName: old.name,
          type: old.saleType,
          quantity: item.quantity,
          variantLabel: size,
          unitPrice: old.price,
          subtotalCents: cents,
        ),
      );
    }
    try {
      for (final p in changed.values) {
        if (!await products.update(p)) {
          throw StateError('No se pudo actualizar.');
        }
      }
    } catch (_) {
      for (final p in original.values) {
        await products.update(p);
      }
      rethrow;
    }
    final sale = Sale(
      id: _sales.length + 1,
      date: DateTime.now(),
      totalCents: total,
      lines: lines,
    );
    _sales.add(sale);
    return sale;
  }

  @override
  Future<List<Sale>> getSales() async => _sales.reversed.toList();
}
