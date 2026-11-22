/// Existencia de una talla concreta (S, M, 38, 39, etc.).
class ProductVariant {
  const ProductVariant({required this.label, required this.stock, this.id});

  final int? id;
  final String label;
  final int stock;

  ProductVariant copyWithStock(int newStock) =>
      ProductVariant(id: id, label: label, stock: newStock);

  ProductVariant withId(int newId) =>
      ProductVariant(id: newId, label: label, stock: stock);

  Map<String, Object?> toMap(int productId) => {
    if (id != null) 'id': id,
    'product_id': productId,
    'label': label.trim(),
    'stock': stock,
  };

  factory ProductVariant.fromMap(Map<String, Object?> row) => ProductVariant(
    id: row['id'] as int,
    label: row['label'] as String,
    stock: row['stock'] as int,
  );
}
