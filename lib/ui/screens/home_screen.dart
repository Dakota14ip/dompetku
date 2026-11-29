import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/widget_settings_provider.dart';
import '../widgets/all_time_summary_card.dart';
import '../widgets/month_selector.dart';
import '../widgets/today_expense_card.dart';
import '../widgets/transaction_form_sheet.dart';
import '../widgets/transaction_list_item.dart';
import 'categories_screen.dart';
import 'widget_settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  StreamSubscription<Uri?>? _widgetClickSub;
  bool _isAddSheetOpen = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkInitialWidgetLaunch();
      });
      try {
        _widgetClickSub = HomeWidget.widgetClicked.listen(
          _handleWidgetUri,
          onError: (Object e) {
            debugPrint('HomeWidget stream error: $e');
          },
        );
      } catch (e) {
        debugPrint('Failed to attach HomeWidget listener: $e');
      }
    }
  }

  @override
  void dispose() {
    _widgetClickSub?.cancel();
    super.dispose();
  }

  Future<void> _checkInitialWidgetLaunch() async {
    try {
      final initialUri = await HomeWidget.initiallyLaunchedFromHomeWidget();
      _handleWidgetUri(initialUri);
    } catch (_) {
      // Abaikan jika tidak tersedia di platform non-widget.
    }
  }

  void _handleWidgetUri(Uri? uri) {
    if (!mounted || uri == null) return;
    if (uri.toString().contains('add_transaction')) {
      _openAddTransactionSheet();
    }
  }

  Future<void> _openAddTransactionSheet() async {
    if (_isAddSheetOpen || !mounted) return;
    _isAddSheetOpen = true;
    try {
      await TransactionFormSheet.show(context);
    } finally {
      _isAddSheetOpen = false;
    }
  }

  void _openCategories(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CategoriesScreen(),
      ),
    );
  }

  void _openWidgetSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const WidgetSettingsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final widgetSettings = context.watch<WidgetSettingsProvider>();
    final transactions = provider.monthlyTransactions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dompetku'),
        actions: [
          IconButton(
            tooltip: 'Kelola Kategori',
            onPressed: () => _openCategories(context),
            icon: const Icon(Icons.category_outlined),
          ),
          IconButton(
            tooltip: 'Pengaturan Widget',
            onPressed: () => _openWidgetSettings(context),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: provider.loadAll,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragEnd: (details) {
            final velocity = details.primaryVelocity ?? 0;
            if (velocity < -250) {
              provider.changeMonth(1);
            } else if (velocity > 250) {
              provider.changeMonth(-1);
            }
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    AllTimeSummaryCard(summary: provider.allTimeSummary),
                    const SizedBox(height: 12),
                    TodayExpenseCard(
                      todayExpense: provider.todayExpenseTotal,
                      dailyLimit: widgetSettings.dailyLimit,
                    ),
                    const SizedBox(height: 12),
                    MonthSelector(
                      selectedMonth: provider.selectedMonth,
                      monthlySummary: provider.monthlySummary,
                      onPreviousMonth: () => provider.changeMonth(-1),
                      onNextMonth: () => provider.changeMonth(1),
                      onResetToCurrentMonth: () =>
                          provider.selectMonth(DateTime.now()),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Transaksi Bulan Ini',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${transactions.length} catatan',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ]),
                ),
              ),
              if (provider.isLoading && transactions.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (transactions.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(32, 24, 32, 96),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_rounded,
                          size: 48,
                          color: AppColors.textMuted.withAlpha(140),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Belum ada transaksi di bulan ini',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Ketuk tombol + Catat di bawah atau geser kiri/kanan untuk pindah bulan.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  sliver: SliverList.separated(
                    itemCount: transactions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final tx = transactions[index];
                      return TransactionListItem(
                        transaction: tx,
                        onTap: () => TransactionFormSheet.show(
                          context,
                          transaction: tx,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddTransactionSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Catat',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
