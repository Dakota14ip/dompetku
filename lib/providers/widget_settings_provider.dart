import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/services/home_widget_sync.dart';
import '../core/utils/image_storage.dart';

class WidgetSettingsProvider extends ChangeNotifier {
  static const String _dailyLimitKey = 'daily_expense_limit';
  static const String _happyKey = 'happy';
  static const String _angryKey = 'angry';
  static const int defaultDailyLimit = 50000;

  final ImagePicker _picker = ImagePicker();

  int _dailyLimit = defaultDailyLimit;
  Uint8List? _happyImageBytes;
  Uint8List? _angryImageBytes;
  bool _isLoading = false;

  int get dailyLimit => _dailyLimit;
  Uint8List? get happyImageBytes => _happyImageBytes;
  Uint8List? get angryImageBytes => _angryImageBytes;
  bool get isLoading => _isLoading;

  bool isOverBudget(int todayExpense) => todayExpense > _dailyLimit;

  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      _dailyLimit = prefs.getInt(_dailyLimitKey) ?? defaultDailyLimit;

      final images = await Future.wait([
        ImageStorage.loadImageBytes(_happyKey),
        ImageStorage.loadImageBytes(_angryKey),
      ]);
      _happyImageBytes = images[0];
      _angryImageBytes = images[1];
      await HomeWidgetSync.updateSettings(_dailyLimit);
    } catch (e) {
      debugPrint('Failed to load widget settings: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateDailyLimit(int newLimit) async {
    final sanitized = newLimit < 0 ? 0 : newLimit;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_dailyLimitKey, sanitized);
    _dailyLimit = sanitized;
    await HomeWidgetSync.updateSettings(_dailyLimit);
    notifyListeners();
  }

  Future<bool> pickHappyImage() async {
    return _pickAndSave(_happyKey, isHappy: true);
  }

  Future<bool> pickAngryImage() async {
    return _pickAndSave(_angryKey, isHappy: false);
  }

  Future<bool> _pickAndSave(String key, {required bool isHappy}) async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      maxHeight: 600,
      imageQuality: 80,
    );
    if (picked == null) return false;

    final bytes = await picked.readAsBytes();
    await ImageStorage.saveImageBytes(key, bytes);
    if (isHappy) {
      _happyImageBytes = bytes;
    } else {
      _angryImageBytes = bytes;
    }
    await HomeWidgetSync.updateSettings(_dailyLimit);
    notifyListeners();
    return true;
  }

  Future<void> clearHappyImage() async {
    await ImageStorage.deleteImage(_happyKey);
    _happyImageBytes = null;
    await HomeWidgetSync.updateSettings(_dailyLimit);
    notifyListeners();
  }

  Future<void> clearAngryImage() async {
    await ImageStorage.deleteImage(_angryKey);
    _angryImageBytes = null;
    await HomeWidgetSync.updateSettings(_dailyLimit);
    notifyListeners();
  }
}
