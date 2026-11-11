import 'package:flutter/material.dart';

import '../models/product.dart';
import '../repositories/product_repository.dart';
import 'product_form.dart';

class EditProductScreen extends StatelessWidget {
  const EditProductScreen({
    super.key,
    required this.repository,
    required this.product,
  });
  final ProductRepository repository;
  final Product product;

  @override
  Widget build(BuildContext context) =>
      ProductForm(repository: repository, product: product);
}
