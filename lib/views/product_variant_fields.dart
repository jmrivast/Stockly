import 'package:flutter/material.dart';

import '../models/product_variant.dart';

class ProductVariantFields extends StatefulWidget {
  const ProductVariantFields({
    super.key,
    this.initial = const [],
    this.onChanged,
  });
  final List<ProductVariant> initial;
  final VoidCallback? onChanged;

  @override
  ProductVariantFieldsState createState() => ProductVariantFieldsState();
}

class _Entry {
  _Entry(String label, String count)
    : label = TextEditingController(text: label),
      count = TextEditingController(text: count);
  final TextEditingController label;
  final TextEditingController count;
  void dispose() {
    label.dispose();
    count.dispose();
  }
}

class ProductVariantFieldsState extends State<ProductVariantFields> {
  late final List<_Entry> _entries = widget.initial.isEmpty
      ? [_Entry('', '0')]
      : [for (final v in widget.initial) _Entry(v.label, '${v.stock}')];

  int get stockTotal =>
      _entries.fold(0, (sum, e) => sum + (int.tryParse(e.count.text) ?? 0));

  List<ProductVariant> get variants => [
    for (final entry in _entries)
      ProductVariant(
        label: entry.label.text.trim(),
        stock: int.parse(entry.count.text.trim()),
      ),
  ];

  void _change() {
    widget.onChanged?.call();
    setState(() {});
  }

  @override
  void dispose() {
    for (final e in _entries) {
      e.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'Tallas y existencias',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      for (var i = 0; i < _entries.length; i++) ...[
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                key: Key('variant-label-$i'),
                controller: _entries[i].label,
                onChanged: (_) => _change(),
                decoration: const InputDecoration(
                  labelText: 'Talla (M, 39...)',
                ),
                validator: (s) =>
                    (s == null || s.trim().isEmpty) ? 'Indica la talla.' : null,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                key: Key('variant-stock-$i'),
                controller: _entries[i].count,
                onChanged: (_) => _change(),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Unidades'),
                validator: (s) =>
                    int.tryParse((s ?? '').trim()) == null ||
                        int.parse(s!.trim()) < 0
                    ? 'Cantidad inválida.'
                    : null,
              ),
            ),
            if (_entries.length > 1)
              IconButton(
                tooltip: 'Quitar talla',
                icon: const Icon(Icons.close),
                onPressed: () => setState(() {
                  final entry = _entries.removeAt(i);
                  // Liberamos los controladores después del ciclo de construcción.
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => entry.dispose(),
                  );
                  widget.onChanged?.call();
                }),
              ),
          ],
        ),
      ],
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => setState(() {
          _entries.add(_Entry('', '0'));
          widget.onChanged?.call();
        }),
        icon: const Icon(Icons.add),
        label: const Text('Agregar talla'),
      ),
      Text('Total: $stockTotal unidades'),
    ],
  );
}
