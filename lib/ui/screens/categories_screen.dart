import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/category_presets.dart';
import '../../data/models/category_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';
import '../widgets/category_form_sheet.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  String _typeLabel(String type) {
    switch (type) {
      case 'income':
        return 'Pemasukan';
      case 'expense':
        return 'Pengeluaran';
      default:
        return 'Pemasukan & Pengeluaran';
    }
  }

  Future<void> _handleDelete(
    BuildContext context,
    CategoryModel category,
  ) async {
    final categoryProvider = context.read<CategoryProvider>();
    final transactionProvider = context.read<TransactionProvider>();

    if (categoryProvider.categories.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Minimal harus ada 1 kategori tersisa.'),
        ),
      );
      return;
    }

    final catId = category.id;
    if (catId == null) return;

    final usageCount = await categoryProvider.countTransactionsForCategory(catId);
    final fallback = categoryProvider.findFallbackCategory(catId);

    if (!context.mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Hapus "${category.name}"?'),
        content: Text(
          usageCount > 0 && fallback != null
              ? 'Kategori ini dipakai oleh $usageCount transaksi. Transaksi tersebut akan dipindahkan ke kategori "${fallback.name}".'
              : 'Kategori yang dihapus tidak dapat dikembalikan.',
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

    if (confirmed == true && context.mounted) {
      await categoryProvider.deleteCategory(
        catId,
        fallbackCategoryId: usageCount > 0 ? fallback?.id : null,
      );
      await transactionProvider.loadAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoryProvider>();
    final categories = provider.categories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Kategori'),
      ),
      body: provider.isLoading && categories.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final cat = categories[index];
                final color = Color(cat.colorValue);
                return Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: color.withAlpha(38),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        CategoryPresets.iconFromCode(cat.iconCode),
                        color: color,
                      ),
                    ),
                    title: Text(
                      cat.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      _typeLabel(cat.type),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit kategori',
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 20,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () =>
                              CategoryFormSheet.show(context, category: cat),
                        ),
                        IconButton(
                          tooltip: 'Hapus kategori',
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: AppColors.expense,
                          ),
                          onPressed: () => _handleDelete(context, cat),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => CategoryFormSheet.show(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Kategori Baru',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
