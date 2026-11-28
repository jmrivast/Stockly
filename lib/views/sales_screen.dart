import 'package:flutter/material.dart';

import 'dart:async';

import '../config/app_config.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../repositories/product_repository.dart';
import '../repositories/sale_repository.dart';
import '../repositories/firestore_product_repository.dart';
import '../repositories/firestore_sale_repository.dart';
import 'shared.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key, required this.products, required this.sales});
  final ProductRepository products;
  final SaleRepository sales;

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final List<StreamSubscription> _changes = [];
  final _quantity = TextEditingController(text: '1');
  List<Product> _products = [];
  List<Sale> _history = [];
  final List<SaleItemInput> _cart = [];
  Product? _selected;
  int? _variantId;
  WeightUnit _unit = WeightUnit.lb;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _reload();
    if (widget.products case final FirestoreProductRepository remote) {
      _changes.add(remote.products.snapshots().listen((_) => _reload()));
    }
    if (widget.sales case final FirestoreSaleRepository remoteSales) {
      _changes.add(remoteSales.sales.snapshots().listen((_) => _reload()));
    }
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final products = await widget.products.getAll();
      final history = await widget.sales.getSales();
      if (!mounted) return;
      setState(() {
        _products = products;
        _history = history;
        _selected = _selected == null
            ? null
            : _products.where((p) => p.id == _selected!.id).firstOrNull;
        _variantId = _selected?.variants.any((v) => v.id == _variantId) == true
            ? _variantId
            : null;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No se pudo cargar ventas e inventario.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    for (final subscription in _changes) {
      subscription.cancel();
    }
    _quantity.dispose();
    super.dispose();
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _addLine() {
    final product = _selected;
    if (product == null || product.id == null) {
      _message('Selecciona un producto.');
      return;
    }
    final value = double.tryParse(_quantity.text.trim().replaceAll(',', '.'));
    if (value == null || !value.isFinite || value <= 0) {
      _message('Introduce una cantidad positiva.');
      return;
    }
    int amount;
    if (product.saleType == SaleType.weight) {
      amount = weightToMilligrams(value, _unit);
    } else {
      if (value != value.roundToDouble()) {
        _message('Las unidades deben ser enteras.');
        return;
      }
      amount = value.toInt();
    }
    if (amount <= 0) {
      _message('Cantidad demasiado pequeña.');
      return;
    }
    if (product.saleType == SaleType.size && _variantId == null) {
      _message('Selecciona una talla.');
      return;
    }
    final selectedVariant = product.variants
        .where((v) => v.id == _variantId)
        .firstOrNull;
    if (product.saleType == SaleType.size && selectedVariant == null) {
      _message('La talla ya no está disponible. Selecciona otra.');
      return;
    }
    final available = selectedVariant?.stock ?? product.stock;
    final reserved = _cart
        .where(
          (line) =>
              line.productId == product.id &&
              (product.saleType != SaleType.size ||
                  line.variantId == _variantId),
        )
        .fold<int>(0, (total, line) => total + line.quantity);
    if (reserved + amount > available) {
      _message('No hay existencias suficientes para añadir esa cantidad.');
      return;
    }
    setState(() {
      _cart.add(
        SaleItemInput(
          productId: product.id!,
          quantity: amount,
          variantId: _variantId,
        ),
      );
      _quantity.text = '1';
    });
  }

  Future<void> _confirm() async {
    if (_cart.isEmpty || _saving) return;
    setState(() => _saving = true);
    try {
      final sale = await widget.sales.registerSale(List.of(_cart));
      if (!mounted) return;
      setState(() => _cart.clear());
      _message('Venta #${sale.id} registrada. Stock actualizado.');
      await _reload();
    } catch (error) {
      if (mounted) {
        _message(
          error is StateError
              ? error.message
              : 'No se pudo registrar la venta. Intenta nuevamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _itemTitle(SaleItemInput line) {
    final product = _products.where((p) => p.id == line.productId).firstOrNull;
    if (product == null) return 'Producto eliminado';
    final size = product.variants
        .where((v) => v.id == line.variantId)
        .firstOrNull;
    final qty = product.saleType == SaleType.weight
        ? '${milligramsToWeight(line.quantity, WeightUnit.lb).toStringAsFixed(2)} lb'
        : '${line.quantity} uds.';
    return '${product.name} · $qty${size == null ? '' : ' · ${size.label}'}';
  }

  int get _totalCents => _cart.fold<int>(0, (total, line) {
    final product = _products.where((p) => p.id == line.productId).firstOrNull;
    return total +
        (product == null ? 0 : saleSubtotalCents(product, line.quantity));
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    bottomNavigationBar: const StockNavigation(selected: 2),
    body: PageBody(
      maxWidth: 720,
      children: [
        text('Ventas', size: 28, weight: FontWeight.w700),
        text(
          'Registra ventas y descuenta existencias automáticamente.',
          color: appMuted(context),
        ),
        if (_loading) const LinearProgressIndicator(),
        if (_error != null) ...[
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          TextButton(onPressed: _reload, child: const Text('Reintentar')),
        ],
        if (_products.isEmpty && !_loading)
          const Text('Primero agrega productos al inventario.'),
        if (_products.isNotEmpty) ...[
          DropdownButtonFormField<int>(
            key: const Key('sale-product'),
            initialValue: _selected?.id,
            decoration: const InputDecoration(labelText: 'Producto'),
            isExpanded: true,
            items: [
              for (final p in _products)
                DropdownMenuItem(
                  value: p.id,
                  child: Text(
                    '${p.name} (${p.stockLabel})',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: _saving
                ? null
                : (id) => setState(() {
                    _selected = _products.where((p) => p.id == id).firstOrNull;
                    _variantId = null;
                    _unit = _selected?.weightUnit ?? WeightUnit.lb;
                  }),
          ),
          if (_selected?.saleType == SaleType.size)
            DropdownButtonFormField<int>(
              key: ValueKey('sale-size-${_selected!.id}'),
              initialValue: _variantId,
              decoration: const InputDecoration(labelText: 'Talla'),
              items: [
                for (final v in _selected!.variants)
                  DropdownMenuItem(
                    value: v.id,
                    child: Text('${v.label} — ${v.stock} disponibles'),
                  ),
              ],
              onChanged: _saving
                  ? null
                  : (id) => setState(() => _variantId = id),
            ),
          if (_selected?.saleType == SaleType.weight)
            DropdownButtonFormField<WeightUnit>(
              key: ValueKey('sale-weight-unit-${_selected!.id}'),
              initialValue: _unit,
              decoration: const InputDecoration(
                labelText: 'Unidad de cantidad',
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
                  : (value) {
                      if (value != null) setState(() => _unit = value);
                    },
            ),
          TextField(
            key: const Key('sale-quantity'),
            controller: _quantity,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: _selected?.saleType == SaleType.weight
                  ? 'Cantidad (${_unit.name})'
                  : 'Cantidad de unidades',
            ),
          ),
          OutlinedButton.icon(
            onPressed: _saving ? null : _addLine,
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Añadir a la venta'),
          ),
        ],
        text('Venta actual', size: 18, weight: FontWeight.w700),
        if (_cart.isEmpty)
          text('Todavía no has agregado productos.', color: appMuted(context)),
        for (var i = 0; i < _cart.length; i++)
          ListTile(
            title: Text(_itemTitle(_cart[i])),
            subtitle: Text('RD\$ ${(_cartPrice(_cart[i])).toStringAsFixed(2)}'),
            trailing: IconButton(
              tooltip: 'Quitar de la venta',
              onPressed: _saving
                  ? null
                  : () => setState(() => _cart.removeAt(i)),
              icon: const Icon(Icons.close),
            ),
          ),
        text(
          'Total: RD\$ ${(_totalCents / 100).toStringAsFixed(2)}',
          size: 20,
          weight: FontWeight.w700,
        ),
        FilledButton.icon(
          key: const Key('confirm-sale'),
          onPressed: _cart.isEmpty || _saving || _loading || _error != null
              ? null
              : _confirm,
          icon: const Icon(Icons.check),
          label: Text(_saving ? 'Registrando…' : 'Confirmar venta'),
        ),
        const Divider(),
        text('Historial de ventas', size: 18, weight: FontWeight.w700),
        if (_history.isEmpty)
          text('No hay ventas registradas.', color: appMuted(context)),
        for (final sale in _history)
          StockCard(
            children: [
              Text(
                'Venta #${sale.id} · ${_dateLabel(sale.date)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              for (final line in sale.lines)
                Text(
                  '${line.productName} (${line.quantityLabel}) · RD\$ ${line.subtotal.toStringAsFixed(2)}',
                ),
              Text(
                'Total: RD\$ ${sale.total.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
      ],
    ),
  );

  double _cartPrice(SaleItemInput line) {
    final product = _products.where((p) => p.id == line.productId).firstOrNull;
    return product == null
        ? 0
        : saleSubtotalCents(product, line.quantity) / 100;
  }

  String _dateLabel(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year} '
      '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';
}
