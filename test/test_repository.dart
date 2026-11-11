import 'package:stockly_v2/models/product.dart';
import 'package:stockly_v2/repositories/product_repository.dart';

Future<ProductRepository> demoRepository() async {
  final repository = InMemoryProductRepository();
  // Datos exclusivos de pruebas; nunca se insertan en la base de la app.
  final products = [
    Product(name: 'Arroz premium', category: 'Alimentos', stock: 18, price: 75),
    Product(
      name: 'Aceite vegetal',
      category: 'Alimentos',
      stock: 3,
      price: 185,
    ),
    Product(name: 'Agua mineral', category: 'Bebidas', stock: 32, price: 25),
    Product(name: 'Café molido', category: 'Alimentos', stock: 4, price: 145),
  ];
  for (final product in products) {
    await repository.add(product);
  }
  return repository;
}
