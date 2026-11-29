import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/utils/date_helper.dart';
import '../database/database_helper.dart';
import '../database/tables.dart';
import '../database/web_memory_store.dart';
import '../models/financial_summary.dart';
import '../models/transaction_model.dart';

class TransactionRepository {
  final DatabaseHelper _dbHelper;

  TransactionRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<List<TransactionModel>> getTransactionsByMonth(int year, int month) async {
    if (kIsWeb) {
      return WebMemoryStore.instance.getTransactionsByMonth(year, month);
    }
    final db = await _dbHelper.database;
    final startIso = DateHelper.startOfMonthIso(year, month);
    final endIso = DateHelper.startOfNextMonthIso(year, month);

    final rows = await db.rawQuery('''
      SELECT
        t.*,
        c.${CategoryColumns.name} AS category_name,
        c.${CategoryColumns.iconCode} AS category_icon_code,
        c.${CategoryColumns.colorValue} AS category_color_value
      FROM ${DbTables.transactions} t
      INNER JOIN ${DbTables.categories} c
        ON t.${TransactionColumns.categoryId} = c.${CategoryColumns.id}
      WHERE t.${TransactionColumns.date} >= ?
        AND t.${TransactionColumns.date} < ?
      ORDER BY t.${TransactionColumns.date} DESC, t.${TransactionColumns.id} DESC
    ''', [startIso, endIso]);

    return rows.map(TransactionModel.fromMap).toList();
  }

  Future<FinancialSummary> getAllTimeSummary() async {
    if (kIsWeb) return WebMemoryStore.instance.getAllTimeSummary();
    final db = await _dbHelper.database;
    final rows = await db.rawQuery('''
      SELECT
        COALESCE(SUM(CASE WHEN ${TransactionColumns.type} = 'income' THEN ${TransactionColumns.amount} ELSE 0 END), 0) AS total_income,
        COALESCE(SUM(CASE WHEN ${TransactionColumns.type} = 'expense' THEN ${TransactionColumns.amount} ELSE 0 END), 0) AS total_expense
      FROM ${DbTables.transactions}
    ''');

    if (rows.isEmpty) return const FinancialSummary();
    return FinancialSummary(
      totalIncome: (rows.first['total_income'] as num?)?.toInt() ?? 0,
      totalExpense: (rows.first['total_expense'] as num?)?.toInt() ?? 0,
    );
  }

  Future<FinancialSummary> getMonthlySummary(int year, int month) async {
    if (kIsWeb) return WebMemoryStore.instance.getMonthlySummary(year, month);
    final db = await _dbHelper.database;
    final startIso = DateHelper.startOfMonthIso(year, month);
    final endIso = DateHelper.startOfNextMonthIso(year, month);

    final rows = await db.rawQuery('''
      SELECT
        COALESCE(SUM(CASE WHEN ${TransactionColumns.type} = 'income' THEN ${TransactionColumns.amount} ELSE 0 END), 0) AS total_income,
        COALESCE(SUM(CASE WHEN ${TransactionColumns.type} = 'expense' THEN ${TransactionColumns.amount} ELSE 0 END), 0) AS total_expense
      FROM ${DbTables.transactions}
      WHERE ${TransactionColumns.date} >= ?
        AND ${TransactionColumns.date} < ?
    ''', [startIso, endIso]);

    if (rows.isEmpty) return const FinancialSummary();
    return FinancialSummary(
      totalIncome: (rows.first['total_income'] as num?)?.toInt() ?? 0,
      totalExpense: (rows.first['total_expense'] as num?)?.toInt() ?? 0,
    );
  }

  /// Menghitung total pengeluaran hari ini.
  /// Method ini disiapkan agar mudah disinkronkan ke Android Home Screen Widget pada Tahap 2.
  Future<int> getTodayExpenseTotal() async {
    if (kIsWeb) return WebMemoryStore.instance.getTodayExpenseTotal();
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final startIso = DateHelper.startOfDayIso(now);
    final endIso = DateHelper.startOfNextDayIso(now);

    final rows = await db.rawQuery('''
      SELECT COALESCE(SUM(${TransactionColumns.amount}), 0) AS total_today
      FROM ${DbTables.transactions}
      WHERE ${TransactionColumns.type} = 'expense'
        AND ${TransactionColumns.date} >= ?
        AND ${TransactionColumns.date} < ?
    ''', [startIso, endIso]);

    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<int> insertTransaction(TransactionModel transaction) async {
    if (kIsWeb) return WebMemoryStore.instance.insertTransaction(transaction);
    final db = await _dbHelper.database;
    return db.insert(DbTables.transactions, transaction.toMap());
  }

  Future<int> updateTransaction(TransactionModel transaction) async {
    if (kIsWeb) return WebMemoryStore.instance.updateTransaction(transaction);
    final db = await _dbHelper.database;
    return db.update(
      DbTables.transactions,
      transaction.toMap(),
      where: '${TransactionColumns.id} = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    if (kIsWeb) return WebMemoryStore.instance.deleteTransaction(id);
    final db = await _dbHelper.database;
    return db.delete(
      DbTables.transactions,
      where: '${TransactionColumns.id} = ?',
      whereArgs: [id],
    );
  }
}
