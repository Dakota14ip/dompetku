import '../database/tables.dart';

class CategoryModel {
  final int? id;
  final String name;
  final String type; // 'expense', 'income', atau 'both'
  final int iconCode;
  final int colorValue;
  final bool isDefault;
  final DateTime createdAt;

  const CategoryModel({
    this.id,
    required this.name,
    required this.type,
    required this.iconCode,
    required this.colorValue,
    this.isDefault = false,
    required this.createdAt,
  });

  bool matchesTransactionType(String transactionType) {
    return type == 'both' || type == transactionType;
  }

  CategoryModel copyWith({
    int? id,
    String? name,
    String? type,
    int? iconCode,
    int? colorValue,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      iconCode: iconCode ?? this.iconCode,
      colorValue: colorValue ?? this.colorValue,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) CategoryColumns.id: id,
      CategoryColumns.name: name,
      CategoryColumns.type: type,
      CategoryColumns.iconCode: iconCode,
      CategoryColumns.colorValue: colorValue,
      CategoryColumns.isDefault: isDefault ? 1 : 0,
      CategoryColumns.createdAt: createdAt.toIso8601String(),
    };
  }

  factory CategoryModel.fromMap(Map<String, Object?> map) {
    return CategoryModel(
      id: map[CategoryColumns.id] as int?,
      name: map[CategoryColumns.name] as String,
      type: map[CategoryColumns.type] as String,
      iconCode: map[CategoryColumns.iconCode] as int,
      colorValue: map[CategoryColumns.colorValue] as int,
      isDefault: (map[CategoryColumns.isDefault] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map[CategoryColumns.createdAt] as String),
    );
  }
}
