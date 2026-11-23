import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/product.dart';
import '../models/product_variant.dart';
import '../models/sale.dart';
import 'firestore_product_repository.dart';
import 'sale_repository.dart';

/// Una transacción evita vender el mismo stock dos veces desde dispositivos distintos.
class FirestoreSaleRepository implements SaleRepository {
  FirestoreSaleRepository(this.products);

  final FirestoreProductRepository products;

  CollectionReference<Map<String, dynamic>> get sales =>
      products.user.collection('sales');

  @override
  Future<Sale> registerSale(List<SaleItemInput> items) async {
    if (items.isEmpty) throw ArgumentError('Selecciona algún producto.');
    return products.db.runTransaction((tx) async {
      final counter = await tx.get(products.counters);
      final id = ((counter.data()?['saleId'] as num?)?.toInt() ?? 0) + 1;
      final refs = {
        for (final item in items)
          item.productId: products.products.doc('${item.productId}'),
      };
      final current = <int, Product>{};
      for (final entry in refs.entries) {
        final doc = await tx.get(entry.value);
        if (!doc.exists) throw StateError('Un producto ya no existe.');
        current[entry.key] = products.fromDocument(doc);
      }
      final updated = Map<int, Product>.from(current);
      final lines = <SaleLine>[];
      var total = 0;
      for (final item in items) {
        if (item.quantity <= 0) throw StateError('Cantidad inválida.');
        final product = updated[item.productId]!;
        if (product.stock < item.quantity) {
          throw StateError('Stock insuficiente de ${product.name}.');
        }
        String? size;
        var variants = product.variants;
        if (product.saleType == SaleType.size) {
          final index = variants.indexWhere(
            (variant) => variant.id == item.variantId,
          );
          if (index < 0) throw StateError('Selecciona una talla válida.');
          final variant = variants[index];
          if (variant.stock < item.quantity) {
            throw StateError('Stock insuficiente de talla ${variant.label}.');
          }
          size = variant.label;
          variants = List<ProductVariant>.of(variants);
          variants[index] = variant.copyWithStock(
            variant.stock - item.quantity,
          );
        } else if (item.variantId != null) {
          throw StateError('Este producto no utiliza tallas.');
        }
        updated[item.productId] = product.copyWith(
          stock: product.stock - item.quantity,
          variants: variants,
        );
        final subtotal = saleSubtotalCents(product, item.quantity);
        total += subtotal;
        lines.add(
          SaleLine(
            productName: product.name,
            quantity: item.quantity,
            type: product.saleType,
            unitPrice: product.price,
            subtotalCents: subtotal,
            variantLabel: size,
          ),
        );
      }
      for (final entry in updated.entries) {
        tx.set(refs[entry.key]!, products.toDocument(entry.value));
      }
      final now = DateTime.now().toUtc();
      tx.set(products.counters, {'saleId': id}, SetOptions(merge: true));
      tx.set(sales.doc('$id'), {
        'created_at': now.toIso8601String(),
        'total_cents': total,
        'lines': [
          for (final line in lines)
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
      return Sale(id: id, date: now, totalCents: total, lines: lines);
    });
  }

  @override
  Future<List<Sale>> getSales() async {
    final snapshot = await sales.get();
    final result = snapshot.docs.map((doc) {
      final data = doc.data();
      return Sale(
        id: int.parse(doc.id),
        date: DateTime.parse(data['created_at'] as String).toLocal(),
        totalCents: (data['total_cents'] as num).toInt(),
        lines: [
          for (final item in data['lines'] as List<dynamic>)
            SaleLine(
              productName: item['product_name'] as String,
              quantity: (item['quantity'] as num).toInt(),
              type: SaleType.values.byName(item['sale_type'] as String),
              unitPrice: (item['unit_price'] as num).toDouble(),
              subtotalCents: (item['subtotal_cents'] as num).toInt(),
              variantLabel: item['variant_label'] as String?,
            ),
        ],
      );
    }).toList();
    result.sort((a, b) => b.id.compareTo(a.id));
    return result;
  }
}
