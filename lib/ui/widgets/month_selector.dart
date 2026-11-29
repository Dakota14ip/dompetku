import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_helper.dart';
import '../../data/models/financial_summary.dart';

class MonthSelector extends StatelessWidget {
  final DateTime selectedMonth;
  final FinancialSummary monthlySummary;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onResetToCurrentMonth;

  const MonthSelector({
    super.key,
    required this.selectedMonth,
    required this.monthlySummary,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onResetToCurrentMonth,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCurrentMonth =
        selectedMonth.year == now.year && selectedMonth.month == now.month;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _NavButton(
                icon: Icons.chevron_left_rounded,
                onTap: onPreviousMonth,
                tooltip: 'Bulan sebelumnya',
              ),
              Expanded(
                child: InkWell(
                  onTap: isCurrentMonth ? null : onResetToCurrentMonth,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        Text(
                          DateHelper.formatMonthYear(selectedMonth),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (!isCurrentMonth)
                          const Text(
                            'Ketuk untuk kembali ke bulan ini',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 10,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              _NavButton(
                icon: Icons.chevron_right_rounded,
                onTap: onNextMonth,
                tooltip: 'Bulan berikutnya',
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MonthlyStat(
                  label: 'Pemasukan Bulan Ini',
                  value: CurrencyFormatter.formatIdr(monthlySummary.totalIncome),
                  color: AppColors.income,
                ),
              ),
              Container(
                width: 1,
                height: 28,
                color: AppColors.border,
              ),
              Expanded(
                child: _MonthlyStat(
                  label: 'Pengeluaran Bulan Ini',
                  value: CurrencyFormatter.formatIdr(monthlySummary.totalExpense),
                  color: AppColors.expense,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  const _NavButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surfaceElevated,
        foregroundColor: AppColors.textPrimary,
        minimumSize: const Size(40, 40),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      icon: Icon(icon, size: 22),
    );
  }
}

class _MonthlyStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MonthlyStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
