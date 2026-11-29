import 'package:flutter/foundation.dart';
import '../core/services/home_widget_sync.dart';
import '../data/models/financial_summary.dart';
import '../data/models/transaction_model.dart';
import '../data/repositories/transaction_repository.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionRepository _repository;

  TransactionProvider({TransactionRepository? repository})
      : _repository = repository ?? TransactionRepository();

  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  List<TransactionModel> _monthlyTransactions = [];
  FinancialSummary _allTimeSummary = const FinancialSummary();
  FinancialSummary _monthlySummary = const FinancialSummary();
  int _todayExpenseTotal = 0;
  bool _isLoading = false;

  DateTime get selectedMonth => _selectedMonth;
  List<TransactionModel> get monthlyTransactions => _monthlyTransactions;
  FinancialSummary get allTimeSummary => _allTimeSummary;
  FinancialSummary get monthlySummary => _monthlySummary;
  int get todayExpenseTotal => _todayExpenseTotal;
  bool get isLoading => _isLoading;

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _fetchData();
    } catch (e) {
      debugPrint('Failed to load transactions: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchData() async {
    final year = _selectedMonth.year;
    final month = _selectedMonth.month;

    final results = await Future.wait([
      _repository.getTransactionsByMonth(year, month),
      _repository.getAllTimeSummary(),
      _repository.getMonthlySummary(year, month),
      _repository.getTodayExpenseTotal(),
    ]);

    _monthlyTransactions = results[0] as List<TransactionModel>;
    _allTimeSummary = results[1] as FinancialSummary;
    _monthlySummary = results[2] as FinancialSummary;
    _todayExpenseTotal = results[3] as int;

    await HomeWidgetSync.updateTodayExpense(_todayExpenseTotal);
  }

  Future<void> changeMonth(int deltaMonths) async {
    _selectedMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + deltaMonths,
    );
    await loadAll();
  }

  Future<void> selectMonth(DateTime monthDate) async {
    _selectedMonth = DateTime(monthDate.year, monthDate.month);
    await loadAll();
  }

  Future<void> addTransaction({
    required String type,
    required int amount,
    required int categoryId,
    required DateTime date,
    required String note,
  }) async {
    final now = DateTime.now();
    final transaction = TransactionModel(
      type: type,
      amount: amount,
      categoryId: categoryId,
      date: date,
      note: note.trim(),
      createdAt: now,
      updatedAt: now,
    );
    await _repository.insertTransaction(transaction);
    await _fetchData();
    notifyListeners();
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    final updated = transaction.copyWith(updatedAt: DateTime.now());
    await _repository.updateTransaction(updated);
    await _fetchData();
    notifyListeners();
  }

  Future<void> deleteTransaction(int id) async {
    await _repository.deleteTransaction(id);
    await _fetchData();
    notifyListeners();
  }
}
