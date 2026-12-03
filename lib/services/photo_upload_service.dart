import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

/// Sube las fotografías a Cloudinary sin exponer una API Secret.
///
/// PARA UNA DEMOSTRACIÓN ACADÉMICA: este método usa un upload preset
/// de tipo Unsigned. Restringe tamaño/formato/carpeta en Cloudinary.
/// En producción usa autenticación y subida firmada desde un backend.
class PhotoUploadService {
  // Valores públicos de Cloudinary: NO coloques aquí tu API Secret.
  static const String cloudName = 'ua6i01oz';
  static const String uploadPreset = 'carslot_unsigned';

  static bool get isConfigured =>
      cloudName != 'REEMPLAZA_CLOUD_NAME' &&
      uploadPreset != 'REEMPLAZA_UPLOAD_PRESET' &&
      cloudName.trim().isNotEmpty &&
      uploadPreset.trim().isNotEmpty;

  static Future<String> uploadPhoto(XFile photo) async {
    if (!isConfigured) {
      throw StateError(
        'Configura cloudName y uploadPreset en photo_upload_service.dart.',
      );
    }

    final bytes = await photo.readAsBytes();
    const maxBytes = 8 * 1024 * 1024;
    if (bytes.isEmpty || bytes.length > maxBytes) {
      throw StateError('La foto está vacía o supera los 8 MB.');
    }

    final uri = Uri.https(
      'api.cloudinary.com',
      '/v1_1/$cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: photo.name.isEmpty ? 'auto.jpg' : photo.name,
        ),
      );

    final streamed = await request.send().timeout(const Duration(seconds: 60));
    final response = await http.Response.fromStream(streamed);
    final data = jsonDecode(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      var reason = 'HTTP ${response.statusCode}';
      if (data is Map && data['error'] is Map) {
        reason = (data['error']['message'] ?? reason).toString();
      }
      throw StateError('Cloudinary no aceptó la foto: $reason');
    }

    if (data is! Map || data['secure_url'] is! String) {
      throw const FormatException('Cloudinary no devolvió secure_url.');
    }

    final imageUrl = (data['secure_url'] as String).trim();
    if (!imageUrl.startsWith('https://')) {
      throw const FormatException('La URL recibida no es HTTPS.');
    }

    return imageUrl;
  }
}
