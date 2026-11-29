import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'tables.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  static const String _dbName = 'dompetku.db';
  static const int _dbVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${DbTables.categories} (
        ${CategoryColumns.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${CategoryColumns.name} TEXT NOT NULL,
        ${CategoryColumns.type} TEXT NOT NULL,
        ${CategoryColumns.iconCode} INTEGER NOT NULL,
        ${CategoryColumns.colorValue} INTEGER NOT NULL,
        ${CategoryColumns.isDefault} INTEGER NOT NULL DEFAULT 0,
        ${CategoryColumns.createdAt} TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.transactions} (
        ${TransactionColumns.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${TransactionColumns.type} TEXT NOT NULL,
        ${TransactionColumns.amount} INTEGER NOT NULL,
        ${TransactionColumns.categoryId} INTEGER NOT NULL,
        ${TransactionColumns.date} TEXT NOT NULL,
        ${TransactionColumns.note} TEXT,
        ${TransactionColumns.createdAt} TEXT NOT NULL,
        ${TransactionColumns.updatedAt} TEXT NOT NULL,
        FOREIGN KEY (${TransactionColumns.categoryId})
          REFERENCES ${DbTables.categories}(${CategoryColumns.id})
          ON DELETE RESTRICT
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_transactions_date ON ${DbTables.transactions}(${TransactionColumns.date})',
    );
    await db.execute(
      'CREATE INDEX idx_transactions_type_date ON ${DbTables.transactions}(${TransactionColumns.type}, ${TransactionColumns.date})',
    );

    await _seedDefaultCategories(db);
  }

  Future<void> _seedDefaultCategories(Database db) async {
    final now = DateTime.now().toIso8601String();
    final defaults = [
      {
        CategoryColumns.name: 'Makan',
        CategoryColumns.type: 'expense',
        CategoryColumns.iconCode: Icons.restaurant_rounded.codePoint,
        CategoryColumns.colorValue: 0xFFFB923C,
        CategoryColumns.isDefault: 1,
        CategoryColumns.createdAt: now,
      },
      {
        CategoryColumns.name: 'Belanja',
        CategoryColumns.type: 'expense',
        CategoryColumns.iconCode: Icons.shopping_bag_rounded.codePoint,
        CategoryColumns.colorValue: 0xFFF472B6,
        CategoryColumns.isDefault: 1,
        CategoryColumns.createdAt: now,
      },
      {
        CategoryColumns.name: 'Transport',
        CategoryColumns.type: 'expense',
        CategoryColumns.iconCode: Icons.directions_car_rounded.codePoint,
        CategoryColumns.colorValue: 0xFF60A5FA,
        CategoryColumns.isDefault: 1,
        CategoryColumns.createdAt: now,
      },
      {
        CategoryColumns.name: 'Gaji',
        CategoryColumns.type: 'income',
        CategoryColumns.iconCode: Icons.payments_rounded.codePoint,
        CategoryColumns.colorValue: 0xFF34D399,
        CategoryColumns.isDefault: 1,
        CategoryColumns.createdAt: now,
      },
      {
        CategoryColumns.name: 'Lainnya',
        CategoryColumns.type: 'both',
        CategoryColumns.iconCode: Icons.category_rounded.codePoint,
        CategoryColumns.colorValue: 0xFF94A3B8,
        CategoryColumns.isDefault: 1,
        CategoryColumns.createdAt: now,
      },
    ];

    final batch = db.batch();
    for (final item in defaults) {
      batch.insert(DbTables.categories, item);
    }
    await batch.commit(noResult: true);
  }
}
