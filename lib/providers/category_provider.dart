import 'package:flutter/foundation.dart';
import '../data/models/category_model.dart';
import '../data/repositories/category_repository.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryRepository _repository;

  CategoryProvider({CategoryRepository? repository})
      : _repository = repository ?? CategoryRepository();

  List<CategoryModel> _categories = [];
  bool _isLoading = false;

  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;

  List<CategoryModel> categoriesForType(String transactionType) {
    return _categories
        .where((c) => c.matchesTransactionType(transactionType))
        .toList();
  }

  CategoryModel? findById(int id) {
    for (final cat in _categories) {
      if (cat.id == id) return cat;
    }
    return null;
  }

  CategoryModel? findFallbackCategory(int excludeId) {
    for (final cat in _categories) {
      if (cat.id != excludeId && cat.name.toLowerCase() == 'lainnya') {
        return cat;
      }
    }
    for (final cat in _categories) {
      if (cat.id != excludeId) return cat;
    }
    return null;
  }

  Future<void> loadCategories() async {
    _isLoading = true;
    notifyListeners();
    try {
      _categories = await _repository.getAllCategories();
    } catch (e) {
      debugPrint('Failed to load categories: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addCategory({
    required String name,
    required String type,
    required int iconCode,
    required int colorValue,
  }) async {
    final category = CategoryModel(
      name: name.trim(),
      type: type,
      iconCode: iconCode,
      colorValue: colorValue,
      isDefault: false,
      createdAt: DateTime.now(),
    );
    await _repository.insertCategory(category);
    await loadCategories();
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _repository.updateCategory(category);
    await loadCategories();
  }

  Future<int> countTransactionsForCategory(int categoryId) {
    return _repository.countTransactionsForCategory(categoryId);
  }

  Future<void> deleteCategory(int categoryId, {int? fallbackCategoryId}) async {
    await _repository.deleteCategory(
      categoryId,
      fallbackCategoryId: fallbackCategoryId,
    );
    await loadCategories();
  }
}
