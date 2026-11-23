import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/product.dart';
import '../models/product_variant.dart';
import '../utils/normalize.dart';
import 'product_repository.dart';

/// Inventario compartido entre dispositivos, aislado por UID en Firestore.
class FirestoreProductRepository implements ProductRepository {
  FirestoreProductRepository(this.db, this.uid);

  final FirebaseFirestore db;
  final String uid;

  DocumentReference<Map<String, dynamic>> get user =>
      db.collection('users').doc(uid);
  CollectionReference<Map<String, dynamic>> get products =>
      user.collection('products');
  CollectionReference<Map<String, dynamic>> get categories =>
      user.collection('categories');
  DocumentReference<Map<String, dynamic>> get counters =>
      user.collection('meta').doc('counters');

  Product fromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final variants = (data['variants'] as List<dynamic>? ?? []).map((entry) {
      final row = Map<String, dynamic>.from(entry as Map);
      return ProductVariant(
        id: (row['id'] as num).toInt(),
        label: row['label'] as String,
        stock: (row['stock'] as num).toInt(),
      );
    }).toList();
    return Product.fromMap({
      ...data,
      'id': int.parse(doc.id),
    }, variants: variants);
  }

  Map<String, dynamic> toDocument(Product product) => {
    ...product.toMap()..remove('id'),
    'variants': [
      for (final variant in product.variants)
        {'id': variant.id, 'label': variant.label, 'stock': variant.stock},
    ],
  };

  Product _withVariantIds(Product product) {
    final highestExisting = product.variants.fold<int>(
      0,
      (max, v) => v.id != null && v.id! > max ? v.id! : max,
    );
    // Una talla eliminada nunca debe prestar su ID a otra talla.
    var next = DateTime.now().microsecondsSinceEpoch;
    if (next <= highestExisting) next = highestExisting + 1;
    return product.copyWith(
      variants: [
        for (final variant in product.variants)
          variant.id == null ? variant.withId(next++) : variant,
      ],
    );
  }

  @override
  Future<List<Product>> getAll({String query = ''}) async {
    final snapshot = await products.get();
    final found = snapshot.docs
        .map(fromDocument)
        .where(
          (product) =>
              normalize('${product.name} ${product.category}')
                  .contains(normalize(query)),
        )
        .toList();
    found.sort((a, b) => a.id!.compareTo(b.id!));
    return found;
  }

  @override
  Future<Product?> findById(int id) async {
    final doc = await products.doc('$id').get();
    return doc.exists ? fromDocument(doc) : null;
  }

  @override
  Future<Product> add(Product product) async {
    if (product.id != null) throw ArgumentError('El producto ya tiene id.');
    validateVariants(product);
    final saved = _withVariantIds(product);
    return db.runTransaction((tx) async {
      final current = await tx.get(counters);
      final id = ((current.data()?['productId'] as num?)?.toInt() ?? 0) + 1;
      tx.set(counters, {'productId': id}, SetOptions(merge: true));
      tx.set(products.doc('$id'), toDocument(saved));
      return saved.withId(id);
    });
  }

  @override
  Future<bool> update(Product product) async {
    if (product.id == null) throw ArgumentError('Falta el id del producto.');
    validateVariants(product);
    final ref = products.doc('${product.id}');
    return db.runTransaction((tx) async {
      if (!(await tx.get(ref)).exists) return false;
      tx.set(ref, toDocument(_withVariantIds(product)));
      return true;
    });
  }

  @override
  Future<bool> delete(int id) async => db.runTransaction((tx) async {
    final ref = products.doc('$id');
    if (!(await tx.get(ref)).exists) return false;
    tx.delete(ref);
    return true;
  });

  @override
  Future<List<String>> getCategories() async {
    final saved = await categories.get();
    final names = saved.docs.map((doc) => doc.data()['name'] as String).toSet();
    names.addAll((await getAll()).map((product) => product.category));
    return names.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  @override
  Future<void> addCategory(String name) async {
    name = name.trim();
    if (name.isEmpty) throw ArgumentError('Introduce un nombre.');
    if ((await getCategories()).any(
      (value) => normalize(value) == normalize(name),
    )) {
      throw ArgumentError('Esta categoría ya existe.');
    }
    await categories.doc(Uri.encodeComponent(normalize(name))).set({
      'name': name,
    });
  }

  @override
  Future<void> deleteCategory(String name) async {
    name = name.trim();
    if ((await getAll()).any(
      (product) => normalize(product.category) == normalize(name),
    )) {
      throw StateError(
        'Esta categoría tiene productos. Cámbialos antes de eliminarla.',
      );
    }
    final ref = categories.doc(Uri.encodeComponent(normalize(name)));
    if (!(await ref.get()).exists) {
      throw StateError('La categoría ya no existe.');
    }
    await ref.delete();
  }
}
