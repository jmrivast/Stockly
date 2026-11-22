import 'package:flutter/material.dart';

import '../repositories/product_repository.dart';
import 'category_delete_dialog.dart';

/// Catálogo compartido por los formularios de alta y edición.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key, required this.repository});
  final ProductRepository repository;
  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _name = TextEditingController();
  late Future<List<String>> _categories = widget.repository.getCategories();
  bool _saving = false;
  String? _error;
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.repository.addCategory(_name.text);
      if (!mounted) return;
      _name.clear();
      setState(() {
        _categories = widget.repository.getCategories();
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Categoría creada.')));
    } catch (error) {
      debugPrint('Error al guardar categoría: $error');
      if (mounted) {
        setState(
          () => _error = error is ArgumentError
              ? error.message.toString()
              : 'No se pudo guardar. Intenta nuevamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _remove(String name) async {
    if (_saving) return;
    final confirmed = await confirmCategoryDeletion(context, name);
    if (!mounted || !confirmed) return;
    setState(() => _saving = true);
    try {
      await widget.repository.deleteCategory(name);
      if (!mounted) return;
      setState(() => _categories = widget.repository.getCategories());
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Categoría eliminada.')));
    } catch (error) {
      if (!mounted) return;
      final message = error is StateError
          ? error.message.toString()
          : 'No se pudo eliminar la categoría.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Categorías')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        TextField(
          controller: _name,
          enabled: !_saving,
          decoration: InputDecoration(
            labelText: 'Nombre de categoría',
            errorText: _error,
          ),
          onSubmitted: (_) => _add(),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _saving ? null : _add,
          icon: const Icon(Icons.add),
          label: Text(_saving ? 'Guardando…' : 'Crear categoría'),
        ),
        const SizedBox(height: 24),
        FutureBuilder<List<String>>(
          future: _categories,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return TextButton(
                onPressed: () {
                  setState(() {
                    _categories = widget.repository.getCategories();
                  });
                },
                child: const Text('Error al cargar. Reintentar'),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.data!.isEmpty) {
              return const Text(
                'Crea tu primera categoría para organizar los productos.',
              );
            }
            return Column(
              children: [
                for (final name in snapshot.data!)
                  ListTile(
                    leading: const Icon(Icons.category_outlined),
                    title: Text(name),
                    trailing: IconButton(
                      key: Key('delete-category-$name'),
                      tooltip: 'Eliminar categoría $name',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: _saving ? null : () => _remove(name),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );
}
