import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../config/app_config.dart';
import '../models/product.dart';
import '../models/product_variant.dart';
import '../repositories/product_repository.dart';
import '../services/product_image_service.dart';
import 'categories_screen.dart';
import 'product_photo_picker.dart';
import 'product_variant_fields.dart';

/// Registro/edición: las categorías son libres, el tipo de venta es fijo.
class ProductForm extends StatefulWidget {
  const ProductForm({super.key, required this.repository, this.product});
  final ProductRepository repository;
  final Product? product;
  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  final _form = GlobalKey<FormState>();
  final _variantsKey = GlobalKey<ProductVariantFieldsState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _category = TextEditingController(text: widget.product?.category);
  late final _price = TextEditingController(
    text: widget.product?.price.toString(),
  );
  late final _stock = TextEditingController(
    text: _initialAmount(widget.product, false),
  );
  late final _minimum = TextEditingController(
    text: _initialAmount(widget.product, true),
  );
  late SaleType _type = widget.product?.saleType ?? SaleType.unit;
  late WeightUnit _unit = widget.product?.weightUnit ?? WeightUnit.lb;
  String? _imagePath;
  XFile? _picked;
  bool _saving = false;
  bool _loadingCategories = true;
  String? _categoryError;
  List<String> _categories = [];

  static String _initialAmount(Product? product, bool minimum) {
    if (product == null) return minimum ? '5' : '';
    final amount = minimum ? product.minimum : product.stock;
    return product.saleType == SaleType.weight
        ? milligramsToWeight(amount, product.weightUnit).toStringAsFixed(3)
        : '$amount';
  }

  @override
  void initState() {
    super.initState();
    _imagePath = widget.product?.imagePath;
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _loadingCategories = true;
      _categoryError = null;
    });
    try {
      final values = await widget.repository.getCategories();
      if (mounted) setState(() => _categories = values);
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

  double? _number(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));

  int? _amount(TextEditingController field) {
    if (_type == SaleType.size) return null;
    if (_type == SaleType.unit) return int.tryParse(field.text.trim());
    final amount = _number(field.text);
    if (amount == null || !amount.isFinite || amount < 0) return null;
    return weightToMilligrams(amount, _unit);
  }

  bool get _lowStock {
    final minimum = _type == SaleType.size
        ? int.tryParse(_minimum.text.trim())
        : _amount(_minimum);
    final stock = _type == SaleType.size
        ? _variantsKey.currentState?.stockTotal
        : _amount(_stock);
    return minimum != null &&
        stock != null &&
        minimum >= 0 &&
        stock >= 0 &&
        stock <= minimum;
  }

  void _changeStock(int delta) {
    final value = int.tryParse(_stock.text.trim()) ?? 0;
    if (delta > 0 && value == 9223372036854775807) return;
    setState(
      () => _stock.text = '${(value + delta).clamp(0, 9223372036854775807)}',
    );
  }

  void _changeUnit(WeightUnit next) {
    if (_unit == next) return;
    for (final controller in [_stock, _minimum]) {
      final amount = _number(controller.text);
      if (amount != null && amount.isFinite && amount >= 0) {
        final grams = weightToMilligrams(amount, _unit);
        controller.text = milligramsToWeight(grams, next).toStringAsFixed(3);
      }
    }
    setState(() => _unit = next);
  }

  @override
  void dispose() {
    for (final c in [_name, _category, _price, _stock, _minimum]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_form.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Revisa los campos marcados antes de guardar.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final variants = _type == SaleType.size
          ? _variantsKey.currentState!.variants
          : <ProductVariant>[];
      final stock = _type == SaleType.size
          ? variants.fold<int>(0, (sum, v) => sum + v.stock)
          : _amount(_stock)!;
      final minimum = _type == SaleType.size
          ? int.parse(_minimum.text.trim())
          : _amount(_minimum)!;
      final photo = _picked == null
          ? _imagePath
          : await persistProductImage(_picked!);
      final product = Product(
        id: widget.product?.id,
        name: _name.text,
        category: _category.text,
        price: _number(_price.text)!,
        stock: stock,
        minimum: minimum,
        saleType: _type,
        weightUnit: _unit,
        imagePath: photo,
        variants: variants,
      );
      if (widget.product == null) {
        await widget.repository.add(product);
      } else if (!await widget.repository.update(product)) {
        throw StateError('El producto ya no existe.');
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      final message =
          error is StateError &&
              (error.message == 'El producto ya no existe.' ||
                  error.message.toString().startsWith('La foto supera'))
          ? error.message
          : 'No se pudo guardar el producto. Intenta nuevamente.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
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
                      for (final c in _categories)
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: _saving || _loadingCategories
                        ? null
                        : (v) => _category.text = v ?? '',
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Selecciona una categoría.'
                        : null,
                  ),
                  if (_loadingCategories) const LinearProgressIndicator(),
                  if (_categoryError != null) ...[
                    Text(
                      _categoryError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: _loadCategories,
                        child: const Text('Reintentar'),
                      ),
                    ),
                  ],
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
                  const SizedBox(height: 12),
                  DropdownButtonFormField<SaleType>(
                    key: const Key('product-sale-type'),
                    initialValue: _type,
                    decoration: const InputDecoration(
                      labelText: 'Tipo de venta',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: SaleType.unit,
                        child: Text('Por unidad'),
                      ),
                      DropdownMenuItem(
                        value: SaleType.weight,
                        child: Text('Por peso (lb/oz)'),
                      ),
                      DropdownMenuItem(
                        value: SaleType.size,
                        child: Text('Por talla'),
                      ),
                    ],
                    onChanged: _saving
                        ? null
                        : (v) {
                            if (v != null) setState(() => _type = v);
                          },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('product-price'),
                    controller: _price,
                    enabled: !_saving,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: _type == SaleType.weight
                          ? 'Precio por libra (RD\$)'
                          : 'Precio (RD\$)',
                    ),
                    validator: (s) {
                      final n = _number(s ?? '');
                      return n == null || !n.isFinite || n < 0
                          ? 'Introduce un precio válido (0 o mayor).'
                          : null;
                    },
                  ),
                  const SizedBox(height: 16),
                  if (_type == SaleType.weight) ...[
                    DropdownButtonFormField<WeightUnit>(
                      initialValue: _unit,
                      key: const Key('weight-unit'),
                      decoration: const InputDecoration(
                        labelText: 'Medir existencias en',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: WeightUnit.lb,
                          child: Text('Libras (lb)'),
                        ),
                        DropdownMenuItem(
                          value: WeightUnit.oz,
                          child: Text('Onzas (oz)'),
                        ),
                      ],
                      onChanged: _saving
                          ? null
                          : (v) {
                              if (v != null) _changeUnit(v);
                            },
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (_type != SaleType.size) ...[
                    TextFormField(
                      key: const Key('product-stock'),
                      controller: _stock,
                      enabled: !_saving,
                      onChanged: (_) => setState(() {}),
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: _type == SaleType.weight,
                      ),
                      decoration: InputDecoration(
                        labelText: _type == SaleType.weight
                            ? 'Peso disponible (${_unit.name})'
                            : 'Cantidad disponible',
                        prefixIcon: _type == SaleType.unit
                            ? IconButton(
                                tooltip: 'Disminuir cantidad',
                                icon: const Icon(Icons.remove),
                                onPressed: _saving
                                    ? null
                                    : () => _changeStock(-1),
                              )
                            : null,
                        suffixIcon: _type == SaleType.unit
                            ? IconButton(
                                tooltip: 'Aumentar cantidad',
                                icon: const Icon(Icons.add),
                                onPressed: _saving
                                    ? null
                                    : () => _changeStock(1),
                              )
                            : null,
                      ),
                      validator: (s) =>
                          _amount(_stock) == null || _amount(_stock)! < 0
                          ? _type == SaleType.unit
                                ? 'Introduce una cantidad entera no negativa.'
                                : 'Introduce un peso válido.'
                          : null,
                    ),
                    const SizedBox(height: 16),
                  ] else ...[
                    ProductVariantFields(
                      key: _variantsKey,
                      initial: widget.product?.saleType == SaleType.size
                          ? widget.product!.variants
                          : const [],
                      onChanged: () => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    key: const Key('product-minimum'),
                    controller: _minimum,
                    enabled: !_saving,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: _type == SaleType.weight,
                    ),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: _type == SaleType.weight
                          ? 'Stock mínimo (${_unit.name})'
                          : 'Stock mínimo',
                      helperText:
                          'Cantidad que activa la alerta de reposición.',
                    ),
                    validator: (s) {
                      final n = _type == SaleType.size
                          ? int.tryParse((s ?? '').trim())
                          : _amount(_minimum);
                      return n == null || n < 0
                          ? 'Introduce un stock mínimo válido.'
                          : null;
                    },
                  ),
                  const SizedBox(height: 16),
                  ProductPhotoPicker(
                    path: _imagePath,
                    picked: _picked,
                    enabled: !_saving,
                    onSelected: (file) => setState(() => _picked = file),
                    onRemove: () => setState(() {
                      _picked = null;
                      _imagePath = null;
                    }),
                  ),
                  if (_lowStock)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: appWarningSurface(context),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: appWarning(context),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Stock bajo: este producto necesita reposición.',
                                style: TextStyle(
                                  color: appWarning(context),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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
