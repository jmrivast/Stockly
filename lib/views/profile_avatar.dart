import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/product_image_service.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.imagePath,
    required this.onPhotoSelected,
    required this.onRemove,
    this.enabled = true,
  });

  final String? imagePath;
  final ValueChanged<XFile> onPhotoSelected;
  final VoidCallback onRemove;
  final bool enabled;

  Future<void> _choose(BuildContext context, ImageSource source) async {
    try {
      final photo = await ImagePicker().pickImage(
        source: source,
        maxWidth: 400,
        imageQuality: 65,
      );
      if (photo != null) {
        onPhotoSelected(photo);
      }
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
    children: [
      CircleAvatar(
        radius: 46,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: ClipOval(
          child: imagePath == null
              ? const Icon(Icons.person_outline, size: 52)
              : (imagePath!.startsWith('users/')
                    ? FutureBuilder(
                        future: loadUserImage(imagePath!),
                        builder: (context, snapshot) => snapshot.data == null
                            ? const Icon(Icons.person_outline, size: 52)
                            : Image.memory(
                                snapshot.data!,
                                width: 92,
                                height: 92,
                                fit: BoxFit.cover,
                              ),
                      )
                    : Image.file(
                        File(imagePath!),
                        key: ValueKey(imagePath),
                        width: 92,
                        height: 92,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.person_outline, size: 52),
                      )),
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        children: [
          TextButton.icon(
            onPressed: enabled
                ? () => _choose(context, ImageSource.gallery)
                : null,
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Galería'),
          ),
          TextButton.icon(
            onPressed: enabled
                ? () => _choose(context, ImageSource.camera)
                : null,
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Cámara'),
          ),
          if (imagePath != null)
            TextButton(
              onPressed: enabled ? onRemove : null,
              child: const Text('Quitar'),
            ),
        ],
      ),
    ],
  );
}
