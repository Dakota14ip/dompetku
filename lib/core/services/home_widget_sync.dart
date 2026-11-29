import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_helper.dart';
import '../utils/image_storage.dart';

/// Menyinkronkan ringkasan pengeluaran hari ini & foto aktif ke Android Home Screen Widget.
/// Di Web (kIsWeb), fungsi ini dilewati agar preview di Chrome tetap berjalan normal.
class HomeWidgetSync {
  HomeWidgetSync._();

  static const String _androidWidgetName = 'DompetkuWidgetProvider';

  static int _lastTodayExpense = 0;
  static int _lastDailyLimit = 50000;

  static Future<void> updateTodayExpense(int todayExpense) async {
    _lastTodayExpense = todayExpense;
    await _sync();
  }

  static Future<void> updateSettings(int dailyLimit) async {
    _lastDailyLimit = dailyLimit;
    await _sync();
  }

  static Future<void> _sync() async {
    if (kIsWeb) return;

    try {
      final isOverBudget = _lastTodayExpense > _lastDailyLimit;
      final activeImageKey = isOverBudget ? 'angry' : 'happy';
      final activeImagePath =
          await ImageStorage.getImagePath(activeImageKey) ?? '';

      final dayName = DateHelper.formatDayName(DateTime.now());
      final formattedExpense = CurrencyFormatter.formatIdr(_lastTodayExpense);

      await Future.wait([
        HomeWidget.saveWidgetData<String>('day_name', dayName),
        HomeWidget.saveWidgetData<String>('today_expense', formattedExpense),
        HomeWidget.saveWidgetData<bool>('is_overbudget', isOverBudget),
        HomeWidget.saveWidgetData<String>('active_image_path', activeImagePath),
      ]);

      await HomeWidget.updateWidget(androidName: _androidWidgetName);
    } catch (_) {
      // Abaikan error platform widget agar tidak mengganggu alur utama aplikasi.
    }
  }
}
