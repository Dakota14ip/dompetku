import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../models/financial_summary.dart';
import '../models/transaction_model.dart';

/// Penyimpanan sementara di memori khusus untuk preview di Flutter Web (kIsWeb),
/// karena sqflite hanya berjalan di Android/iOS.
class WebMemoryStore {
  WebMemoryStore._() {
    _seedDefaultCategories();
  }

  static final WebMemoryStore instance = WebMemoryStore._();

  final List<CategoryModel> _categories = [];
  final List<TransactionModel> _transactions = [];
  int _nextCategoryId = 1;
  int _nextTransactionId = 1;

  void _seedDefaultCategories() {
    final now = DateTime.now();
    final defaults = [
      CategoryModel(
        id: _nextCategoryId++,
        name: 'Makan',
        type: 'expense',
        iconCode: Icons.restaurant_rounded.codePoint,
        colorValue: 0xFFFB923C,
        isDefault: true,
        createdAt: now,
      ),
      CategoryModel(
        id: _nextCategoryId++,
        name: 'Belanja',
        type: 'expense',
        iconCode: Icons.shopping_bag_rounded.codePoint,
        colorValue: 0xFFF472B6,
        isDefault: true,
        createdAt: now,
      ),
      CategoryModel(
        id: _nextCategoryId++,
        name: 'Transport',
        type: 'expense',
        iconCode: Icons.directions_car_rounded.codePoint,
        colorValue: 0xFF60A5FA,
        isDefault: true,
        createdAt: now,
      ),
      CategoryModel(
        id: _nextCategoryId++,
        name: 'Gaji',
        type: 'income',
        iconCode: Icons.payments_rounded.codePoint,
        colorValue: 0xFF34D399,
        isDefault: true,
        createdAt: now,
      ),
      CategoryModel(
        id: _nextCategoryId++,
        name: 'Lainnya',
        type: 'both',
        iconCode: Icons.category_rounded.codePoint,
        colorValue: 0xFF94A3B8,
        isDefault: true,
        createdAt: now,
      ),
    ];
    _categories.addAll(defaults);
  }

  // --- Categories ---

  List<CategoryModel> getAllCategories() {
    final list = List<CategoryModel>.from(_categories);
    list.sort((a, b) {
      if (a.isDefault != b.isDefault) {
        return a.isDefault ? -1 : 1;
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return list;
  }

  int insertCategory(CategoryModel category) {
    final id = _nextCategoryId++;
    _categories.add(category.copyWith(id: id));
    return id;
  }

  int updateCategory(CategoryModel category) {
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index == -1) return 0;
    _categories[index] = category;
    return 1;
  }

  int countTransactionsForCategory(int categoryId) {
    return _transactions.where((t) => t.categoryId == categoryId).length;
  }

  void deleteCategory(int categoryId, {int? fallbackCategoryId}) {
    if (fallbackCategoryId != null && fallbackCategoryId != categoryId) {
      for (var i = 0; i < _transactions.length; i++) {
        if (_transactions[i].categoryId == categoryId) {
          _transactions[i] =
              _transactions[i].copyWith(categoryId: fallbackCategoryId);
        }
      }
    }
    _categories.removeWhere((c) => c.id == categoryId);
  }

  // --- Transactions ---

  List<TransactionModel> getTransactionsByMonth(int year, int month) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 1);

    final catMap = {for (final c in _categories) c.id: c};
    final filtered = _transactions.where((t) {
      return !t.date.isBefore(start) && t.date.isBefore(end);
    }).map((t) {
      final cat = catMap[t.categoryId];
      return t.copyWith(
        categoryName: cat?.name,
        categoryIconCode: cat?.iconCode,
        categoryColorValue: cat?.colorValue,
      );
    }).toList();

    filtered.sort((a, b) {
      final dateCmp = b.date.compareTo(a.date);
      if (dateCmp != 0) return dateCmp;
      return (b.id ?? 0).compareTo(a.id ?? 0);
    });

    return filtered;
  }

  FinancialSummary getAllTimeSummary() {
    return _summarize(_transactions);
  }

  FinancialSummary getMonthlySummary(int year, int month) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 1);
    final filtered = _transactions.where(
      (t) => !t.date.isBefore(start) && t.date.isBefore(end),
    );
    return _summarize(filtered);
  }

  int getTodayExpenseTotal() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day + 1);
    var total = 0;
    for (final t in _transactions) {
      if (t.isExpense && !t.date.isBefore(start) && t.date.isBefore(end)) {
        total += t.amount;
      }
    }
    return total;
  }

  FinancialSummary _summarize(Iterable<TransactionModel> items) {
    var income = 0;
    var expense = 0;
    for (final t in items) {
      if (t.isIncome) {
        income += t.amount;
      } else if (t.isExpense) {
        expense += t.amount;
      }
    }
    return FinancialSummary(totalIncome: income, totalExpense: expense);
  }

  int insertTransaction(TransactionModel transaction) {
    final id = _nextTransactionId++;
    _transactions.add(transaction.copyWith(id: id));
    return id;
  }

  int updateTransaction(TransactionModel transaction) {
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index == -1) return 0;
    _transactions[index] = transaction;
    return 1;
  }

  int deleteTransaction(int id) {
    final before = _transactions.length;
    _transactions.removeWhere((t) => t.id == id);
    return before - _transactions.length;
  }
}
