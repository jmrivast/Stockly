import 'product_variant.dart';

enum SaleType { unit, weight, size }

enum WeightUnit { lb, oz }

const double milligramsPerPound = 453592.37;
const double milligramsPerOunce = milligramsPerPound / 16;

/// El peso se almacena como miligramos enteros; `price` es RD$ por libra.
int weightToMilligrams(double amount, WeightUnit unit) =>
    (amount * (unit == WeightUnit.lb ? milligramsPerPound : milligramsPerOunce))
        .round();

double milligramsToWeight(int milligrams, WeightUnit unit) =>
    milligrams /
    (unit == WeightUnit.lb ? milligramsPerPound : milligramsPerOunce);

class Product {
  Product({
    this.id,
    required String name,
    required String category,
    required this.price,
    required this.stock,
    this.minimum = 5,
    this.saleType = SaleType.unit,
    this.weightUnit = WeightUnit.lb,
    this.imagePath,
    this.variants = const [],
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

  final int? id;
  final String name;
  final String category;
  final double price;
  final int stock;
  final int minimum;
  final SaleType saleType;
  final WeightUnit weightUnit;
  final String? imagePath;
  final List<ProductVariant> variants;

  bool get lowStock => stock <= minimum;
  String get stockLabel => saleType == SaleType.weight
      ? '${milligramsToWeight(stock, weightUnit).toStringAsFixed(2)} ${weightUnit.name}'
      : '$stock unidades';
  String get minimumLabel => saleType == SaleType.weight
      ? '${milligramsToWeight(minimum, weightUnit).toStringAsFixed(2)} ${weightUnit.name}'
      : '$minimum unidades';
  String get priceLabel =>
      saleType == SaleType.weight ? 'por lb' : 'por unidad';

  Product withId(int newId) => copyWith(id: newId);
  Product copyWith({int? id, int? stock, List<ProductVariant>? variants}) =>
      Product(
        id: id ?? this.id,
        name: name,
        category: category,
        price: price,
        stock: stock ?? this.stock,
        minimum: minimum,
        saleType: saleType,
        weightUnit: weightUnit,
        imagePath: imagePath,
        variants: variants ?? this.variants,
      );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'category': category,
    'price': price,
    'stock': stock,
    'minimum': minimum,
    'sale_type': saleType.name,
    'weight_unit': weightUnit.name,
    'image_path': imagePath,
  };

  factory Product.fromMap(
    Map<String, Object?> row, {
    List<ProductVariant> variants = const [],
  }) => Product(
    id: row['id'] as int,
    name: row['name'] as String,
    category: row['category'] as String,
    price: (row['price'] as num).toDouble(),
    stock: row['stock'] as int,
    minimum: row['minimum'] as int,
    saleType: SaleType.values.byName((row['sale_type'] as String?) ?? 'unit'),
    weightUnit: WeightUnit.values.byName(
      (row['weight_unit'] as String?) ?? 'lb',
    ),
    imagePath: row['image_path'] as String?,
    variants: variants,
  );
}
