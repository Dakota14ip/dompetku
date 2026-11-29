import 'dart:io';
import 'dart:typed_data';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _prefsPathKey(String key) => 'widget_image_path_$key';

Future<Uint8List?> loadImageBytes(String key) async {
  final prefs = await SharedPreferences.getInstance();
  final filePath = prefs.getString(_prefsPathKey(key));
  if (filePath == null || filePath.isEmpty) return null;

  final file = File(filePath);
  if (!await file.exists()) return null;
  return file.readAsBytes();
}

Future<void> saveImageBytes(String key, Uint8List bytes) async {
  final dir = await getApplicationDocumentsDirectory();
  final filePath = p.join(dir.path, 'widget_$key.jpg');
  final file = File(filePath);
  await file.writeAsBytes(bytes, flush: true);

  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_prefsPathKey(key), filePath);
}

Future<void> deleteImage(String key) async {
  final prefs = await SharedPreferences.getInstance();
  final filePath = prefs.getString(_prefsPathKey(key));
  if (filePath != null && filePath.isNotEmpty) {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }
  await prefs.remove(_prefsPathKey(key));
}

Future<String?> getImagePath(String key) async {
  final prefs = await SharedPreferences.getInstance();
  final filePath = prefs.getString(_prefsPathKey(key));
  if (filePath == null || filePath.isEmpty) return null;
  if (!await File(filePath).exists()) return null;
  return filePath;
}
