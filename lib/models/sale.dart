import 'product.dart';

/// Cantidad: unidades para venta normal/tallas, miligramos para venta por peso.
class SaleItemInput {
  const SaleItemInput({
    required this.productId,
    required this.quantity,
    this.variantId,
  });
  final int productId;
  final int quantity;
  final int? variantId;
}

class SaleLine {
  const SaleLine({
    required this.productName,
    required this.quantity,
    required this.type,
    required this.unitPrice,
    required this.subtotalCents,
    this.variantLabel,
  });

  final String productName;
  final int quantity;
  final SaleType type;
  final String? variantLabel;
  final double unitPrice;
  final int subtotalCents;

  double get subtotal => subtotalCents / 100;
  String get quantityLabel => type == SaleType.weight
      ? '${milligramsToWeight(quantity, WeightUnit.lb).toStringAsFixed(2)} lb'
      : '$quantity uds.${variantLabel == null ? '' : ' · $variantLabel'}';
}

class Sale {
  const Sale({
    required this.id,
    required this.date,
    required this.totalCents,
    required this.lines,
  });
  final int id;
  final DateTime date;
  final int totalCents;
  final List<SaleLine> lines;
  double get total => totalCents / 100;
}

int saleSubtotalCents(Product product, int quantity) {
  if (quantity <= 0) throw ArgumentError('La cantidad debe ser positiva.');
  if (product.saleType == SaleType.weight) {
    return (product.price * 100 * quantity / milligramsPerPound).round();
  }
  return (product.price * 100).round() * quantity;
}
