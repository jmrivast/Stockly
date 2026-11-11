import 'package:stockly_v2/models/demo_product.dart';
import 'package:stockly_v2/models/product.dart';
import 'package:stockly_v2/repositories/product_repository.dart';

Future<ProductRepository> demoRepository() async {
  final repository = InMemoryProductRepository();
  for (final p in demoProducts) {
    await repository.add(
      Product(
        name: p.name,
        category: p.category,
        price: p.price,
        stock: p.stock,
        minimum: p.minimum,
      ),
    );
  }
  return repository;
}
