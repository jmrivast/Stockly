import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

/// Copia la imagen a un directorio persistente de la app (Android/iOS).
Future<String> persistProductImage(XFile picked) async {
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
