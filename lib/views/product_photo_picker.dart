import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/product_image_service.dart';

class ProductPhotoPicker extends StatelessWidget {
  const ProductPhotoPicker({
    super.key,
    this.path,
    this.picked,
    required this.onSelected,
    required this.onRemove,
    this.enabled = true,
  });
  final String? path;
  final XFile? picked;
  final ValueChanged<XFile> onSelected;
  final VoidCallback onRemove;
  final bool enabled;

  Future<void> _choose(BuildContext context, ImageSource source) async {
    try {
      final image = await ImagePicker().pickImage(
        source: source,
        maxWidth: 640,
        imageQuality: 65,
      );
      if (image != null) onSelected(image);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo abrir la foto. Revisa los permisos e intenta de nuevo.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ProductPhoto(
        imagePath: picked?.path ?? path,
        height: 145,
        width: double.infinity,
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: enabled
                ? () => _choose(context, ImageSource.gallery)
                : null,
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Elegir foto'),
          ),
          OutlinedButton.icon(
            onPressed: enabled
                ? () => _choose(context, ImageSource.camera)
                : null,
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Tomar foto'),
          ),
          if (path != null || picked != null)
            TextButton(
              onPressed: enabled ? onRemove : null,
              child: const Text('Quitar foto'),
            ),
        ],
      ),
    ],
  );
}

class ProductPhoto extends StatelessWidget {
  const ProductPhoto({
    super.key,
    this.imagePath,
    this.height = 72,
    this.width = 72,
  });
  final String? imagePath;
  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        Icons.add_a_photo_outlined,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
        size: 38,
      ),
    );
    if (imagePath == null || imagePath!.isEmpty) return placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: (imagePath!.startsWith('users/')
          ? FutureBuilder(
              future: loadUserImage(imagePath!),
              builder: (context, snapshot) => snapshot.data == null
                  ? placeholder
                  : Image.memory(
                      snapshot.data!,
                      width: width,
                      height: height,
                      fit: BoxFit.cover,
                    ),
            )
          : Image.file(
              File(imagePath!),
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
            )),
    );
  }
}
