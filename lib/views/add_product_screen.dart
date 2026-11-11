import 'package:flutter/material.dart';

import '../repositories/product_repository.dart';
import 'product_form.dart';

class AddProductScreen extends StatelessWidget {
  const AddProductScreen({super.key, required this.repository});
  final ProductRepository repository;

  @override
  Widget build(BuildContext context) => ProductForm(repository: repository);
}
