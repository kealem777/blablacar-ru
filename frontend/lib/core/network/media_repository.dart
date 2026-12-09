import 'dart:convert';
import 'dart:typed_data';

import 'api_client.dart';

class MediaRepository {
  final ApiClient _api;

  const MediaRepository(this._api);

  /// Загружает изображение (`avatar`, `vehicle_photo`, `sts_document`) в PostgreSQL
  /// и возвращает относительный URL вида `/api/v1/media/<uuid>`.
  Future<String> uploadImageBytes(
    Uint8List bytes, {
    required String kind,
  }) async {
    final mimeType = _detectMimeType(bytes);
    final data = await _api.post<Map<String, dynamic>>(
      '/media/upload',
      data: {
        'kind': kind,
        'mime_type': mimeType,
        'data_base64': base64Encode(bytes),
      },
    );
    return (data['url'] ?? '').toString();
  }

  static String _detectMimeType(Uint8List bytes) {
    if (bytes.length >= 4 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'image/png';
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'image/webp';
    }
    return 'image/jpeg';
  }
}
