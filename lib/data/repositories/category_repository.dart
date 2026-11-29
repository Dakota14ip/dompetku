import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/tables.dart';
import '../database/web_memory_store.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final DatabaseHelper _dbHelper;

  CategoryRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<List<CategoryModel>> getAllCategories() async {
    if (kIsWeb) return WebMemoryStore.instance.getAllCategories();
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.categories,
      orderBy: '${CategoryColumns.isDefault} DESC, ${CategoryColumns.name} ASC',
    );
    return rows.map(CategoryModel.fromMap).toList();
  }

  Future<int> insertCategory(CategoryModel category) async {
    if (kIsWeb) return WebMemoryStore.instance.insertCategory(category);
    final db = await _dbHelper.database;
    return db.insert(DbTables.categories, category.toMap());
  }

  Future<int> updateCategory(CategoryModel category) async {
    if (kIsWeb) return WebMemoryStore.instance.updateCategory(category);
    final db = await _dbHelper.database;
    return db.update(
      DbTables.categories,
      category.toMap(),
      where: '${CategoryColumns.id} = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> countTransactionsForCategory(int categoryId) async {
    if (kIsWeb) {
      return WebMemoryStore.instance.countTransactionsForCategory(categoryId);
    }
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM ${DbTables.transactions} WHERE ${TransactionColumns.categoryId} = ?',
      [categoryId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Menghapus kategori. Jika masih dipakai transaksi dan [fallbackCategoryId]
  /// diberikan, transaksi dipindahkan ke kategori pengganti terlebih dahulu.
  Future<void> deleteCategory(
    int categoryId, {
    int? fallbackCategoryId,
  }) async {
    if (kIsWeb) {
      WebMemoryStore.instance.deleteCategory(
        categoryId,
        fallbackCategoryId: fallbackCategoryId,
      );
      return;
    }
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      if (fallbackCategoryId != null && fallbackCategoryId != categoryId) {
        await txn.update(
          DbTables.transactions,
          {TransactionColumns.categoryId: fallbackCategoryId},
          where: '${TransactionColumns.categoryId} = ?',
          whereArgs: [categoryId],
        );
      }
      await txn.delete(
        DbTables.categories,
        where: '${CategoryColumns.id} = ?',
        whereArgs: [categoryId],
      );
    });
  }
}
