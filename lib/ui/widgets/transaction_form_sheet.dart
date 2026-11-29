import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/category_presets.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_helper.dart';
import '../../data/models/category_model.dart';
import '../../data/models/transaction_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';

class TransactionFormSheet extends StatefulWidget {
  final TransactionModel? existingTransaction;

  const TransactionFormSheet({
    super.key,
    this.existingTransaction,
  });

  static Future<void> show(
    BuildContext context, {
    TransactionModel? transaction,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => TransactionFormSheet(existingTransaction: transaction),
    );
  }

  @override
  State<TransactionFormSheet> createState() => _TransactionFormSheetState();
}

class _TransactionFormSheetState extends State<TransactionFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  late String _type;
  late DateTime _selectedDate;
  int? _selectedCategoryId;
  bool _isSaving = false;

  bool get _isEditing => widget.existingTransaction != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTransaction;
    _type = existing?.type ?? 'expense';
    _selectedDate = existing?.date ?? DateTime.now();
    _selectedCategoryId = existing?.categoryId;
    _amountController = TextEditingController(
      text: existing != null
          ? CurrencyFormatter.formatNumber(existing.amount)
          : '',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onTypeChanged(String newType, List<CategoryModel> availableCategories) {
    setState(() {
      _type = newType;
      final stillValid =
          availableCategories.any((c) => c.id == _selectedCategoryId);
      if (!stillValid) {
        _selectedCategoryId =
            availableCategories.isNotEmpty ? availableCategories.first.id : null;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDate.hour,
          _selectedDate.minute,
        );
      });
    }
  }

  Future<void> _save(List<CategoryModel> availableCategories) async {
    if (!_formKey.currentState!.validate()) return;

    final categoryId = _selectedCategoryId ??
        (availableCategories.isNotEmpty ? availableCategories.first.id : null);
    if (categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kategori terlebih dahulu')),
      );
      return;
    }

    final amount = CurrencyFormatter.parseDigits(_amountController.text);
    if (amount <= 0) return;

    setState(() => _isSaving = true);
    try {
      final provider = context.read<TransactionProvider>();
      if (_isEditing) {
        await provider.updateTransaction(
          widget.existingTransaction!.copyWith(
            type: _type,
            amount: amount,
            categoryId: categoryId,
            date: _selectedDate,
            note: _noteController.text.trim(),
          ),
        );
      } else {
        await provider.addTransaction(
          type: _type,
          amount: amount,
          categoryId: categoryId,
          date: _selectedDate,
          note: _noteController.text.trim(),
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan transaksi: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _confirmDelete() async {
    final existing = widget.existingTransaction;
    if (existing?.id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Hapus Transaksi?'),
        content: const Text(
          'Transaksi yang dihapus tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<TransactionProvider>().deleteTransaction(existing!.id!);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();
    final availableCategories = categoryProvider.categoriesForType(_type);

    final effectiveCategoryId =
        availableCategories.any((c) => c.id == _selectedCategoryId)
            ? _selectedCategoryId
            : (availableCategories.isNotEmpty
                ? availableCategories.first.id
                : null);

    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEditing ? 'Edit Transaksi' : 'Catat Transaksi',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (_isEditing)
                    IconButton(
                      onPressed: _isSaving ? null : _confirmDelete,
                      tooltip: 'Hapus transaksi',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.expense,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _TypeTab(
                      label: 'Pengeluaran',
                      selected: _type == 'expense',
                      activeColor: AppColors.expense,
                      onTap: () => _onTypeChanged(
                        'expense',
                        categoryProvider.categoriesForType('expense'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _TypeTab(
                      label: 'Pemasukan',
                      selected: _type == 'income',
                      activeColor: AppColors.income,
                      onTap: () => _onTypeChanged(
                        'income',
                        categoryProvider.categoriesForType('income'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  _ThousandsSeparatorFormatter(),
                ],
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
                decoration: const InputDecoration(
                  labelText: 'Nominal',
                  prefixText: 'Rp ',
                  hintText: '0',
                ),
                validator: (val) {
                  final parsed = CurrencyFormatter.parseDigits(val ?? '');
                  if (parsed <= 0) {
                    return 'Masukkan nominal lebih dari 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Kategori',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              if (availableCategories.isEmpty)
                const Text(
                  'Belum ada kategori untuk tipe ini.',
                  style: TextStyle(color: AppColors.textMuted),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: availableCategories.map((cat) {
                    final selected = cat.id == effectiveCategoryId;
                    final catColor = Color(cat.colorValue);
                    return ChoiceChip(
                      selected: selected,
                      onSelected: (_) {
                        setState(() => _selectedCategoryId = cat.id);
                      },
                      avatar: Icon(
                        CategoryPresets.iconFromCode(cat.iconCode),
                        size: 16,
                        color: selected ? catColor : AppColors.textSecondary,
                      ),
                      label: Text(cat.name),
                      selectedColor: catColor.withAlpha(48),
                      backgroundColor: AppColors.surfaceElevated,
                      side: BorderSide(
                        color: selected ? catColor : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        color: selected
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal',
                    prefixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                  ),
                  child: Text(
                    DateHelper.formatFullDate(_selectedDate),
                    style: const TextStyle(color: AppColors.textPrimary),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
                maxLength: 80,
                decoration: const InputDecoration(
                  labelText: 'Catatan singkat (opsional)',
                  hintText: 'Mis. Makan siang, bensin, dll.',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed:
                    _isSaving ? null : () => _save(availableCategories),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  _isSaving
                      ? 'Menyimpan...'
                      : (_isEditing ? 'Simpan Perubahan' : 'Simpan Transaksi'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _TypeTab({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? activeColor.withAlpha(38) : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? activeColor : AppColors.border,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? activeColor : AppColors.textSecondary,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class _ThousandsSeparatorFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = CurrencyFormatter.parseDigits(newValue.text);
    if (newValue.text.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final formatted = CurrencyFormatter.formatNumber(digits);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
