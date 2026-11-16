import 'categories_screen.dart';

import 'package:flutter/material.dart';

import '../models/product.dart';
import '../repositories/product_repository.dart';

/// Formulario común: las pantallas públicas determinan si agrega o edita.
class ProductForm extends StatefulWidget {
  const ProductForm({super.key, required this.repository, this.product});
  final ProductRepository repository;
  final Product? product;

  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _category = TextEditingController(text: widget.product?.category);
  late final _price = TextEditingController(
    text: widget.product?.price.toString(),
  );
  late final _stock = TextEditingController(
    text: widget.product?.stock.toString(),
  );
  bool _saving = false;
  List<String> _categories = [];
  bool _loadingCategories = true;
  String? _categoryError;
  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _loadingCategories = true;
      _categoryError = null;
    });
    try {
      final categories = await widget.repository.getCategories();
      if (mounted) setState(() => _categories = categories);
    } catch (_) {
      if (mounted) {
        setState(
          () => _categoryError = 'No se pudieron cargar las categorías.',
        );
      }
    } finally {
      if (mounted) setState(() => _loadingCategories = false);
    }
  }

  void _changeStock(int delta) {
    final current = (int.tryParse(_stock.text.trim()) ?? 0).clamp(
      0,
      9223372036854775807,
    );
    if (delta > 0 && current == 9223372036854775807) return;
    final next = (current + delta).clamp(0, 9223372036854775807);
    _stock.text = '$next';
  }

  @override
  void dispose() {
    for (final controller in [_name, _category, _price, _stock]) {
      controller.dispose();
    }
    super.dispose();
  }

  double? _parsePrice(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final product = Product(
        id: widget.product?.id,
        name: _name.text,
        category: _category.text,
        price: _parsePrice(_price.text)!,
        stock: int.parse(_stock.text.trim()),
        minimum: widget.product?.minimum ?? 5,
      );
      if (widget.product == null) {
        await widget.repository.add(product);
      } else if (!await widget.repository.update(product)) {
        throw StateError('El producto ya no existe.');
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo guardar el producto. Intenta nuevamente.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          widget.product == null ? 'Agregar producto' : 'Editar producto',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: const Key('product-name'),
                    controller: _name,
                    enabled: !_saving,
                    decoration: const InputDecoration(labelText: 'Nombre'),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Introduce un nombre.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    key: ValueKey('product-category-${_categories.join('|')}'),
                    initialValue: _categories.contains(_category.text)
                        ? _category.text
                        : null,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Categoría'),
                    items: [
                      for (final category in _categories)
                        DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ),
                    ],
                    onChanged: _saving || _loadingCategories
                        ? null
                        : (value) => _category.text = value ?? '',
                    validator: (value) =>
                        value == null ? 'Introduce una categoría.' : null,
                  ),
                  if (_loadingCategories) const LinearProgressIndicator(),
                  if (_categoryError != null)
                    TextButton(
                      onPressed: _loadCategories,
                      child: Text('$_categoryError Reintentar'),
                    ),
                  TextButton.icon(
                    onPressed: _saving
                        ? null
                        : () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CategoriesScreen(
                                  repository: widget.repository,
                                ),
                              ),
                            );
                            if (mounted) await _loadCategories();
                          },
                    icon: const Icon(Icons.category_outlined),
                    label: const Text('Administrar categorías'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('product-price'),
                    controller: _price,
                    enabled: !_saving,
                    decoration: const InputDecoration(labelText: 'Precio'),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) {
                      final price = _parsePrice(v ?? '');
                      return price == null || !price.isFinite || price < 0
                          ? 'Introduce un precio válido (0 o mayor).'
                          : null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('product-stock'),
                    controller: _stock,
                    enabled: !_saving,
                    decoration: InputDecoration(
                      labelText: 'Cantidad',
                      prefixIcon: IconButton(
                        tooltip: 'Disminuir cantidad',
                        onPressed: _saving ? null : () => _changeStock(-1),
                        icon: const Icon(Icons.remove),
                      ),
                      suffixIcon: IconButton(
                        tooltip: 'Aumentar cantidad',
                        onPressed: _saving ? null : () => _changeStock(1),
                        icon: const Icon(Icons.add),
                      ),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final stock = int.tryParse((v ?? '').trim());
                      return stock == null ||
                              stock < 0 ||
                              stock > 9223372036854775807
                          ? 'Introduce una cantidad entera no negativa.'
                          : null;
                    },
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? 'Guardando…' : 'Guardar producto'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
