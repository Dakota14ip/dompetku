import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_helper.dart';

class WidgetLivePreview extends StatelessWidget {
  final int todayExpense;
  final int dailyLimit;
  final Uint8List? happyImageBytes;
  final Uint8List? angryImageBytes;
  final VoidCallback? onAddTap;

  const WidgetLivePreview({
    super.key,
    required this.todayExpense,
    required this.dailyLimit,
    this.happyImageBytes,
    this.angryImageBytes,
    this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    final isOverBudget = todayExpense > dailyLimit;
    final activeImage = isOverBudget ? angryImageBytes : happyImageBytes;
    final accentColor = isOverBudget ? AppColors.expense : AppColors.income;
    final dayName = DateHelper.formatDayName(DateTime.now());

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 230),
        child: AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isOverBudget ? AppColors.expense : AppColors.border,
                width: isOverBudget ? 2 : 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isOverBudget ? AppColors.expense : Colors.black)
                      .withAlpha(70),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22.5),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (activeImage != null)
                    Image.memory(
                      activeImage,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    )
                  else
                    _FallbackBackground(isOverBudget: isOverBudget),
                  // Lapisan gradasi gelap tipis agar teks tetap kontras & terbaca.
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.black.withAlpha(175),
                          Colors.black.withAlpha(105),
                          (isOverBudget ? const Color(0xFF450A0A) : Colors.black)
                              .withAlpha(155),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Pojok kiri atas: Nama hari, label, & nominal hari ini
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: accentColor.withAlpha(46),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: accentColor.withAlpha(140),
                                ),
                              ),
                              child: Text(
                                dayName,
                                style: TextStyle(
                                  color: isOverBudget
                                      ? const Color(0xFFFCA5A5)
                                      : AppColors.textPrimary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Pengeluaran Hari Ini',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              CurrencyFormatter.formatIdr(todayExpense),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isOverBudget
                                    ? const Color(0xFFFCA5A5)
                                    : Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        // Pojok kiri bawah: Tombol + Tambah
                        Material(
                          color: isOverBudget
                              ? AppColors.expense
                              : AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: onAddTap,
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.add_rounded,
                                    size: 16,
                                    color: isOverBudget
                                        ? Colors.white
                                        : const Color(0xFF06202C),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Tambah',
                                    style: TextStyle(
                                      color: isOverBudget
                                          ? Colors.white
                                          : const Color(0xFF06202C),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FallbackBackground extends StatelessWidget {
  final bool isOverBudget;

  const _FallbackBackground({required this.isOverBudget});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isOverBudget
              ? const [Color(0xFF3B1219), Color(0xFF1F1218)]
              : const [Color(0xFF122B39), Color(0xFF131B24)],
        ),
      ),
      child: Align(
        alignment: Alignment.bottomRight,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Icon(
            isOverBudget
                ? Icons.sentiment_very_dissatisfied_rounded
                : Icons.sentiment_satisfied_alt_rounded,
            size: 54,
            color: (isOverBudget ? AppColors.expense : AppColors.income)
                .withAlpha(65),
          ),
        ),
      ),
    );
  }
}
