
import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';
import 'categories_screen.dart';

/// Formulario compartido para agregar y editar productos.
class ProductForm extends StatefulWidget {
  const ProductForm({
    super.key,
    required this.repository,
    this.product,
  });

  final ProductRepository repository;
  final Product? product;

  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  final _form = GlobalKey<FormState>();

  late final _name = TextEditingController(
    text: widget.product?.name,
  );

  late final _category = TextEditingController(
    text: widget.product?.category,
  );

  late final _price = TextEditingController(
    text: widget.product?.price.toString(),
  );

  late final _stock = TextEditingController(
    text: widget.product?.stock.toString(),
  );

  // Persona 4: stock mínimo editable.
  late final _minimum = TextEditingController(
    text: (widget.product?.minimum ?? 5).toString(),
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
      final categories =
          await widget.repository.getCategories();

      if (mounted) {
        setState(() => _categories = categories);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _categoryError =
              'No se pudieron cargar las categorías.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loadingCategories = false);
      }
    }
  }

  // Aumentar o disminuir existencias.
  void _changeStock(int delta) {
    final current =
        (int.tryParse(_stock.text.trim()) ?? 0)
            .clamp(0, 9223372036854775807);

    if (delta > 0 &&
        current == 9223372036854775807) {
      return;
    }

    final next =
        (current + delta).clamp(
          0,
          9223372036854775807,
        );

    setState(() {
      _stock.text = '$next';
    });
  }

  // Persona 4: detectar existencias bajas.
  bool get _hasLowStock {
    final stock = int.tryParse(_stock.text.trim());
    final minimum =
        int.tryParse(_minimum.text.trim());

    if (stock == null || minimum == null) {
      return false;
    }

    if (stock < 0 || minimum < 0) {
      return false;
    }

    return stock <= minimum;
  }

  double? _parsePrice(String value) {
    return double.tryParse(
      value.trim().replaceAll(',', '.'),
    );
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _category,
      _price,
      _stock,
      _minimum,
    ]) {
      controller.dispose();
    }

    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;

    // Validar todos los campos antes de guardar.
    if (!_form.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Revisa los campos marcados antes de guardar.',
          ),
        ),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final product = Product(
        id: widget.product?.id,
        name: _name.text,
        category: _category.text,
        price: _parsePrice(_price.text)!,
        stock: int.parse(_stock.text.trim()),
        minimum: int.parse(_minimum.text.trim()),
      );

      if (widget.product == null) {
        await widget.repository.add(product);
      } else {
        final updated =
            await widget.repository.update(product);

        if (!updated) {
          throw StateError(
            'El producto ya no existe.',
          );
        }
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo guardar el producto. '
            'Intenta nuevamente.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.product == null
                ? 'Agregar producto'
                : 'Editar producto',
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 600,
              ),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                  children: [
                    // Nombre.
                    TextFormField(
                      key: const Key('product-name'),
                      controller: _name,
                      enabled: !_saving,
                      decoration: const InputDecoration(
                        labelText: 'Nombre',
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Introduce un nombre.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Categoría.
                    DropdownButtonFormField<String>(
                      key: ValueKey(
                        'product-category-${_categories.join('|')}',
                      ),
                      initialValue:
                          _categories.contains(
                            _category.text,
                          )
                          ? _category.text
                          : null,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Categoría',
                      ),
                      items: [
                        for (final category
                            in _categories)
                          DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          ),
                      ],
                      onChanged:
                          _saving || _loadingCategories
                          ? null
                          : (value) {
                              _category.text =
                                  value ?? '';
                            },
                      validator: (value) =>
                          value == null
                          ? 'Introduce una categoría.'
                          : null,
                    ),

                    if (_loadingCategories)
                      const LinearProgressIndicator(),

                    if (_categoryError != null)
                      TextButton(
                        onPressed: _loadCategories,
                        child: Text(
                          '$_categoryError Reintentar',
                        ),
                      ),

                    TextButton.icon(
                      onPressed: _saving
                          ? null
                          : () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      CategoriesScreen(
                                    repository:
                                        widget.repository,
                                  ),
                                ),
                              );

                              if (mounted) {
                                await _loadCategories();
                              }
                            },
                      icon: const Icon(
                        Icons.category_outlined,
                      ),
                      label: const Text(
                        'Administrar categorías',
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Precio.
                    TextFormField(
                      key: const Key('product-price'),
                      controller: _price,
                      enabled: !_saving,
                      keyboardType:
                          const TextInputType
                              .numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Precio (RD\$)',
                      ),
                      validator: (value) {
                        final price = _parsePrice(
                          value ?? '',
                        );

                        if (price == null ||
                            !price.isFinite ||
                            price < 0) {
                          return 'Introduce un precio válido (0 o mayor).';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Stock actual.
                    TextFormField(
                      key: const Key('product-stock'),
                      controller: _stock,
                      enabled: !_saving,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Cantidad disponible',
                        prefixIcon: IconButton(
                          tooltip: 'Disminuir cantidad',
                          onPressed: _saving
                              ? null
                              : () => _changeStock(-1),
                          icon: const Icon(Icons.remove),
                        ),
                        suffixIcon: IconButton(
                          tooltip: 'Aumentar cantidad',
                          onPressed: _saving
                              ? null
                              : () => _changeStock(1),
                          icon: const Icon(Icons.add),
                        ),
                      ),
                      validator: (value) {
                        final stock = int.tryParse(
                          (value ?? '').trim(),
                        );

                        if (stock == null || stock < 0) {
                          return 'Introduce una cantidad entera no negativa.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Persona 4: campo de stock mínimo.
                    TextFormField(
                      key: const Key('product-minimum'),
                      controller: _minimum,
                      enabled: !_saving,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Stock mínimo',
                        hintText: 'Ejemplo: 5',
                        helperText:
                            'Cantidad que activa la alerta de reposición.',
                      ),
                      validator: (value) {
                        final minimum = int.tryParse(
                          (value ?? '').trim(),
                        );

                        if (minimum == null ||
                            minimum < 0) {
                          return 'Introduce un stock mínimo entero no negativo.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Persona 4: advertencia dinámica.
                    if (_hasLowStock)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4E5),
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: warning,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Stock bajo: este producto '
                                'necesita reposición.',
                                style: TextStyle(
                                  color: warning,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 24),

                    // Guardar producto.
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      child: Text(
                        _saving
                            ? 'Guardando…'
                            : 'Guardar producto',
                      ),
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
}
