import 'dart:typed_data';
import 'image_storage_web.dart' if (dart.library.io) 'image_storage_io.dart'
    as impl;

/// Helper penyimpanan gambar lintas platform (Android file lokal, Web base64).
class ImageStorage {
  ImageStorage._();

  static Future<Uint8List?> loadImageBytes(String key) {
    return impl.loadImageBytes(key);
  }

  static Future<void> saveImageBytes(String key, Uint8List bytes) {
    return impl.saveImageBytes(key, bytes);
  }

  static Future<void> deleteImage(String key) {
    return impl.deleteImage(key);
  }

  static Future<String?> getImagePath(String key) {
    return impl.getImagePath(key);
  }
}
