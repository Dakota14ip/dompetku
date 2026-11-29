import 'package:intl/intl.dart';

class DateHelper {
  DateHelper._();

  /// Nama hari dalam Bahasa Indonesia, mis. "Minggu".
  static String formatDayName(DateTime date) {
    return DateFormat('EEEE', 'id_ID').format(date);
  }

  /// Nama bulan dan tahun, mis. "November 2026".
  static String formatMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy', 'id_ID').format(date);
  }

  /// Format tanggal singkat untuk item transaksi, mis. "29 Nov 2026".
  static String formatShortDate(DateTime date) {
    return DateFormat('dd MMM yyyy', 'id_ID').format(date);
  }

  /// Format tanggal lengkap untuk form input, mis. "Minggu, 29 Nov 2026".
  static String formatFullDate(DateTime date) {
    return DateFormat('EEEE, dd MMM yyyy', 'id_ID').format(date);
  }

  /// Awal hari (00:00:00) dalam format ISO-8601.
  static String startOfDayIso(DateTime date) {
    return DateTime(date.year, date.month, date.day).toIso8601String();
  }

  /// Awal hari berikutnya (exclusive upper bound) dalam format ISO-8601.
  static String startOfNextDayIso(DateTime date) {
    return DateTime(date.year, date.month, date.day + 1).toIso8601String();
  }

  /// Awal bulan (tanggal 1, 00:00:00) dalam format ISO-8601.
  static String startOfMonthIso(int year, int month) {
    return DateTime(year, month, 1).toIso8601String();
  }

  /// Awal bulan berikutnya (exclusive upper bound) dalam format ISO-8601.
  static String startOfNextMonthIso(int year, int month) {
    return DateTime(year, month + 1, 1).toIso8601String();
  }

  /// Mengecek apakah dua tanggal berada di hari kalender yang sama.
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
