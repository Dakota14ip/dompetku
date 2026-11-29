import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/widget_settings_provider.dart';
import '../widgets/transaction_form_sheet.dart';
import '../widgets/widget_live_preview.dart';

class WidgetSettingsScreen extends StatefulWidget {
  const WidgetSettingsScreen({super.key});

  @override
  State<WidgetSettingsScreen> createState() => _WidgetSettingsScreenState();
}

class _WidgetSettingsScreenState extends State<WidgetSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _limitController;
  bool _isSavingLimit = false;

  @override
  void initState() {
    super.initState();
    final initialLimit = context.read<WidgetSettingsProvider>().dailyLimit;
    _limitController = TextEditingController(
      text: CurrencyFormatter.formatNumber(initialLimit),
    );
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _saveDailyLimit() async {
    if (!_formKey.currentState!.validate()) return;
    final parsed = CurrencyFormatter.parseDigits(_limitController.text);

    setState(() => _isSavingLimit = true);
    try {
      await context.read<WidgetSettingsProvider>().updateDailyLimit(parsed);
      if (mounted) {
        FocusScope.of(context).unfocus();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Batas harian disimpan: ${CurrencyFormatter.formatIdr(parsed)}',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingLimit = false);
    }
  }

  Future<void> _pickImage({required bool isHappy}) async {
    try {
      final provider = context.read<WidgetSettingsProvider>();
      final saved = isHappy
          ? await provider.pickHappyImage()
          : await provider.pickAngryImage();
      if (saved && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isHappy
                  ? 'Foto Seneng (Aman) berhasil diperbarui'
                  : 'Foto Marah (Overbudget) berhasil diperbarui',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memilih foto: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<WidgetSettingsProvider>();
    final todayExpense = context.watch<TransactionProvider>().todayExpenseTotal;
    final isOverBudget = settings.isOverBudget(todayExpense);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Widget'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Live Preview Widget (2x2)',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (isOverBudget ? AppColors.expense : AppColors.income)
                      .withAlpha(36),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isOverBudget ? AppColors.expense : AppColors.income,
                  ),
                ),
                child: Text(
                  isOverBudget ? 'Overbudget' : 'Aman',
                  style: TextStyle(
                    color: isOverBudget ? AppColors.expense : AppColors.income,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          WidgetLivePreview(
            todayExpense: todayExpense,
            dailyLimit: settings.dailyLimit,
            happyImageBytes: settings.happyImageBytes,
            angryImageBytes: settings.angryImageBytes,
            onAddTap: () => TransactionFormSheet.show(context),
          ),
          const SizedBox(height: 8),
          Text(
            isOverBudget
                ? 'Pengeluaran hari ini melebihi batas (${CurrencyFormatter.formatIdr(settings.dailyLimit)}). Menampilkan Foto Marah.'
                : 'Pengeluaran hari ini masih dalam batas (${CurrencyFormatter.formatIdr(settings.dailyLimit)}). Menampilkan Foto Seneng.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Batas Pengeluaran Harian',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Widget otomatis berganti ke Foto Marah jika pengeluaran hari ini melewati batas ini.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _limitController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      _LimitThousandsFormatter(),
                    ],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Batas Harian',
                      prefixText: 'Rp ',
                      hintText: '50.000',
                    ),
                    validator: (val) {
                      final parsed = CurrencyFormatter.parseDigits(val ?? '');
                      if (parsed <= 0) {
                        return 'Masukkan batas harian lebih dari 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _isSavingLimit ? null : _saveDailyLimit,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _isSavingLimit ? 'Menyimpan...' : 'Simpan Batas Harian',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Foto Kustom Widget',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          _PhotoPickerCard(
            title: 'Foto Seneng (Aman)',
            subtitle: 'Ditampilkan saat pengeluaran <= batas harian',
            accentColor: AppColors.income,
            imageBytes: settings.happyImageBytes,
            fallbackIcon: Icons.sentiment_satisfied_alt_rounded,
            onPick: () => _pickImage(isHappy: true),
            onClear: settings.happyImageBytes != null
                ? settings.clearHappyImage
                : null,
          ),
          const SizedBox(height: 10),
          _PhotoPickerCard(
            title: 'Foto Marah (Overbudget)',
            subtitle: 'Ditampilkan saat pengeluaran > batas harian',
            accentColor: AppColors.expense,
            imageBytes: settings.angryImageBytes,
            fallbackIcon: Icons.sentiment_very_dissatisfied_rounded,
            onPick: () => _pickImage(isHappy: false),
            onClear: settings.angryImageBytes != null
                ? settings.clearAngryImage
                : null,
          ),
        ],
      ),
    );
  }
}

class _PhotoPickerCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color accentColor;
  final Uint8List? imageBytes;
  final IconData fallbackIcon;
  final VoidCallback onPick;
  final VoidCallback? onClear;

  const _PhotoPickerCard({
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.imageBytes,
    required this.fallbackIcon,
    required this.onPick,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 56,
              height: 56,
              color: accentColor.withAlpha(32),
              child: imageBytes != null
                  ? Image.memory(
                      imageBytes!,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    )
                  : Icon(fallbackIcon, color: accentColor, size: 28),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (onClear != null)
            IconButton(
              tooltip: 'Hapus foto',
              onPressed: onClear,
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
          FilledButton.tonal(
            onPressed: onPick,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(imageBytes != null ? 'Ganti' : 'Pilih'),
          ),
        ],
      ),
    );
  }
}

class _LimitThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final digits = CurrencyFormatter.parseDigits(newValue.text);
    final formatted = CurrencyFormatter.formatNumber(digits);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
