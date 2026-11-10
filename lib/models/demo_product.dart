class DemoProduct {
  final String name, category;
  final int stock, minimum;
  final double price;
  const DemoProduct(
    this.name,
    this.category,
    this.stock,
    this.price, {
    this.minimum = 5,
  });
  bool get lowStock => stock <= minimum;
}

const demoProducts = [
  DemoProduct('Arroz premium', 'Alimentos', 18, 75),
  DemoProduct('Aceite vegetal', 'Alimentos', 3, 185),
  DemoProduct('Agua mineral', 'Bebidas', 32, 25),
  DemoProduct('Café molido', 'Alimentos', 4, 145),
];
String normalize(String value) {
  var result = value.toLowerCase().trim();
  const chars = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
    'ñ': 'n',
  };
  chars.forEach((from, to) => result = result.replaceAll(from, to));
  return result;
}
