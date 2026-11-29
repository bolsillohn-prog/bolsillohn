import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

// "Adjuntar recibo": camara o galeria, con compresion basica para no pasar
// los 8 MB que acepta el backend.
Future<String?> mostrarSelectorRecibo(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Adjuntar recibo', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Tomar foto'),
              onTap: () async {
                final archivo = await _elegir(ImageSource.camera);
                if (context.mounted) Navigator.pop(context, archivo);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.image_outlined),
              title: const Text('Elegir de la galería'),
              onTap: () async {
                final archivo = await _elegir(ImageSource.gallery);
                if (context.mounted) Navigator.pop(context, archivo);
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<String?> _elegir(ImageSource origen) async {
  final imagen = await ImagePicker().pickImage(
    source: origen,
    maxWidth: 1600,
    imageQuality: 80,
  );
  return imagen?.path;
}
