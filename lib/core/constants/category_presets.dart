import 'package:flutter/material.dart';

/// Preset ikon dan warna untuk kategori agar aman dari icon tree-shaking saat build release.
class CategoryPresets {
  CategoryPresets._();

  static const List<IconData> icons = [
    Icons.restaurant_rounded,
    Icons.shopping_bag_rounded,
    Icons.directions_car_rounded,
    Icons.payments_rounded,
    Icons.category_rounded,
    Icons.home_rounded,
    Icons.bolt_rounded,
    Icons.local_cafe_rounded,
    Icons.medical_services_rounded,
    Icons.school_rounded,
    Icons.sports_esports_rounded,
    Icons.flight_rounded,
    Icons.card_giftcard_rounded,
    Icons.savings_rounded,
    Icons.trending_up_rounded,
    Icons.work_rounded,
    Icons.pets_rounded,
    Icons.subscriptions_rounded,
  ];

  static const List<int> colorValues = [
    0xFFFB923C, // Oranye
    0xFFF472B6, // Pink
    0xFF60A5FA, // Biru
    0xFF34D399, // Hijau
    0xFF94A3B8, // Abu-abu
    0xFFA78BFA, // Ungu
    0xFFFBBF24, // Kuning
    0xFFF87171, // Merah
    0xFF2DD4BF, // Teal
    0xFF38BDF8, // Cyan
  ];

  static final Map<int, IconData> _iconMap = {
    for (final icon in icons) icon.codePoint: icon,
  };

  /// Mengembalikan const IconData dari codePoint agar ikon tetap muncul di release build.
  static IconData iconFromCode(int codePoint) {
    return _iconMap[codePoint] ?? Icons.category_rounded;
  }
}
