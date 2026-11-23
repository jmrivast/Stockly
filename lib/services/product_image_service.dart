import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../config/remote_data_config.dart';

const maxImageBytes = 800000;

Future<String> persistProductImage(XFile picked) async {
  if (!remoteDataEnabled) return _saveLocally(picked);
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) throw StateError('Inicia sesión para guardar fotos.');
  return uploadUserImage(uid, File(picked.path));
}

/// Cada foto ocupa su propio documento, sin requerir Firebase Storage de pago.
Future<String> uploadUserImage(String uid, File image) async {
  final bytes = await image.readAsBytes();
  if (bytes.length > maxImageBytes) {
    throw StateError('La foto supera 800 KB. Elige una imagen más pequeña.');
  }
  final ref = FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('images')
      .doc();
  await ref.set({'bytes': Blob(bytes), 'name': path.basename(image.path)});
  return ref.path;
}

Future<Uint8List?> loadUserImage(String documentPath) async {
  final doc = await FirebaseFirestore.instance.doc(documentPath).get();
  return (doc.data()?['bytes'] as Blob?)?.bytes;
}

Future<String> _saveLocally(XFile picked) async {
  final root = await getApplicationDocumentsDirectory();
  final folder = Directory(path.join(root.path, 'stockly_product_images'));
  await folder.create(recursive: true);
  final extension = path.extension(picked.name).toLowerCase();
  final safeExt = ['.jpg', '.jpeg', '.png', '.webp'].contains(extension)
      ? extension
      : '.jpg';
  final filename = 'product_${DateTime.now().microsecondsSinceEpoch}$safeExt';
  final destination = File(path.join(folder.path, filename));
  await destination.writeAsBytes(await picked.readAsBytes(), flush: true);
  return destination.path;
}
