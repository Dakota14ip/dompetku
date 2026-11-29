import '../database/tables.dart';

class TransactionModel {
  final int? id;
  final String type; // 'income' atau 'expense'
  final int amount;
  final int categoryId;
  final DateTime date;
  final String note;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Field opsional hasil JOIN dengan tabel categories untuk tampilan list.
  final String? categoryName;
  final int? categoryIconCode;
  final int? categoryColorValue;

  const TransactionModel({
    this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.date,
    this.note = '',
    required this.createdAt,
    required this.updatedAt,
    this.categoryName,
    this.categoryIconCode,
    this.categoryColorValue,
  });

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';

  TransactionModel copyWith({
    int? id,
    String? type,
    int? amount,
    int? categoryId,
    DateTime? date,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? categoryName,
    int? categoryIconCode,
    int? categoryColorValue,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      categoryName: categoryName ?? this.categoryName,
      categoryIconCode: categoryIconCode ?? this.categoryIconCode,
      categoryColorValue: categoryColorValue ?? this.categoryColorValue,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) TransactionColumns.id: id,
      TransactionColumns.type: type,
      TransactionColumns.amount: amount,
      TransactionColumns.categoryId: categoryId,
      TransactionColumns.date: date.toIso8601String(),
      TransactionColumns.note: note,
      TransactionColumns.createdAt: createdAt.toIso8601String(),
      TransactionColumns.updatedAt: updatedAt.toIso8601String(),
    };
  }

  factory TransactionModel.fromMap(Map<String, Object?> map) {
    return TransactionModel(
      id: map[TransactionColumns.id] as int?,
      type: map[TransactionColumns.type] as String,
      amount: map[TransactionColumns.amount] as int,
      categoryId: map[TransactionColumns.categoryId] as int,
      date: DateTime.parse(map[TransactionColumns.date] as String),
      note: (map[TransactionColumns.note] as String?) ?? '',
      createdAt: DateTime.parse(map[TransactionColumns.createdAt] as String),
      updatedAt: DateTime.parse(map[TransactionColumns.updatedAt] as String),
      categoryName: map['category_name'] as String?,
      categoryIconCode: map['category_icon_code'] as int?,
      categoryColorValue: map['category_color_value'] as int?,
    );
  }
}
