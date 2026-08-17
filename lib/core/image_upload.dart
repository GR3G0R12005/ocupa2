import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_service.dart';

/// Utilidad para elegir una imagen (cámara/galería), convertirla a data URI y
/// subirla a `/uploads`. Devuelve la URL pública o null si se cancela/falla.
class ImageUpload {
  ImageUpload._();
  static final _picker = ImagePicker();

  static String _mimeFor(String path) {
    final p = path.toLowerCase();
    if (p.endsWith('.png')) return 'image/png';
    if (p.endsWith('.webp')) return 'image/webp';
    if (p.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }

  /// Muestra un selector de origen y devuelve la URL subida.
  static Future<String?> pickAndUpload(BuildContext context, ApiService api) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Tomar foto'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Elegir de la galería'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return null;

    final XFile? file =
        await _picker.pickImage(source: source, imageQuality: 80, maxWidth: 1600);
    if (file == null) return null;

    if (!context.mounted) return null;
    // Indicador de subida.
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final bytes = await file.readAsBytes();
      final mime = file.mimeType ?? _mimeFor(file.path);
      final dataUri = 'data:$mime;base64,${base64Encode(bytes)}';
      final url = await api.uploadImage(dataUri, filename: file.name);
      return url;
    } catch (_) {
      return null;
    } finally {
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
    }
  }
}
