/// Producto del inventario. Un id nulo identifica un producto aún no guardado.
class Product {
  final int? id;
  final String name;
  final String category;
  final double price;
  final int stock;
  final int minimum;

  Product({
    this.id,
    required String name,
    required String category,
    required this.price,
    required this.stock,
    this.minimum = 5,
  }) : name = name.trim(),
       category = category.trim() {
    if (this.name.isEmpty ||
        this.category.isEmpty ||
        !price.isFinite ||
        price < 0 ||
        stock < 0 ||
        minimum < 0) {
      throw ArgumentError('Datos de producto inválidos.');
    }
  }

  bool get lowStock => stock <= minimum;

  Product withId(int id) => Product(
    id: id,
    name: name,
    category: category,
    price: price,
    stock: stock,
    minimum: minimum,
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'category': category,
    'price': price,
    'stock': stock,
    'minimum': minimum,
  };

  factory Product.fromMap(Map<String, Object?> map) => Product(
    id: map['id'] as int,
    name: map['name'] as String,
    category: map['category'] as String,
    price: (map['price'] as num).toDouble(),
    stock: map['stock'] as int,
    minimum: map['minimum'] as int,
  );
}
