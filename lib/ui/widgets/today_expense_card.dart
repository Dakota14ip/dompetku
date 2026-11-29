import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';

class TodayExpenseCard extends StatelessWidget {
  final int todayExpense;
  final int dailyLimit;

  const TodayExpenseCard({
    super.key,
    required this.todayExpense,
    required this.dailyLimit,
  });

  @override
  Widget build(BuildContext context) {
    final isOverBudget = todayExpense > dailyLimit;
    final progress = dailyLimit > 0
        ? (todayExpense / dailyLimit).clamp(0.0, 1.0)
        : (todayExpense > 0 ? 1.0 : 0.0);

    final Color barColor;
    if (isOverBudget) {
      barColor = AppColors.expense;
    } else if (progress >= 0.8) {
      barColor = AppColors.warning;
    } else {
      barColor = AppColors.income;
    }

    final diff = (dailyLimit - todayExpense).abs();
    final statusText = isOverBudget
        ? 'Melebihi batas ${CurrencyFormatter.formatIdr(diff)}'
        : 'Sisa batas ${CurrencyFormatter.formatIdr(diff)}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isOverBudget ? AppColors.expense.withAlpha(140) : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: (isOverBudget ? AppColors.expense : AppColors.primary)
                      .withAlpha(32),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.today_rounded,
                  color: isOverBudget ? AppColors.expense : AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pengeluaran Hari Ini',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Batas harian: ${CurrencyFormatter.formatIdr(dailyLimit)}',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                CurrencyFormatter.formatIdr(todayExpense),
                style: TextStyle(
                  color: isOverBudget ? AppColors.expense : AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.surfaceElevated,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                statusText,
                style: TextStyle(
                  color: isOverBudget ? AppColors.expense : AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: isOverBudget ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: TextStyle(
                  color: barColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
