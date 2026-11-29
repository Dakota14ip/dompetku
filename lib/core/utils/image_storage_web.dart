import 'dart:convert';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';

String _prefsKey(String key) => 'widget_image_b64_$key';

Future<Uint8List?> loadImageBytes(String key) async {
  final prefs = await SharedPreferences.getInstance();
  final encoded = prefs.getString(_prefsKey(key));
  if (encoded == null || encoded.isEmpty) return null;
  try {
    return base64Decode(encoded);
  } catch (_) {
    return null;
  }
}

Future<void> saveImageBytes(String key, Uint8List bytes) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_prefsKey(key), base64Encode(bytes));
}

Future<void> deleteImage(String key) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_prefsKey(key));
}

Future<String?> getImagePath(String key) async => null;
