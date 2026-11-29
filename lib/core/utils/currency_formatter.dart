import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _idrFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static final NumberFormat _numberFormat = NumberFormat.decimalPattern('id_ID');

  /// Format angka menjadi "Rp 150.000" (atau "-Rp 150.000" jika negatif).
  static String formatIdr(int amount) {
    if (amount < 0) {
      return '-${_idrFormat.format(amount.abs())}';
    }
    return _idrFormat.format(amount);
  }

  /// Format angka ribuan tanpa simbol mata uang, mis. "150.000".
  static String formatNumber(int amount) {
    return _numberFormat.format(amount);
  }

  /// Mengambil nilai integer dari teks input yang mungkin berisi titik/koma/simbol.
  static int parseDigits(String raw) {
    final digitsOnly = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return 0;
    return int.tryParse(digitsOnly) ?? 0;
  }
}
