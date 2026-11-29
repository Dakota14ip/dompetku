class DbTables {
  DbTables._();

  static const String categories = 'categories';
  static const String transactions = 'transactions';
}

class CategoryColumns {
  CategoryColumns._();

  static const String id = 'id';
  static const String name = 'name';
  static const String type = 'type';
  static const String iconCode = 'icon_code';
  static const String colorValue = 'color_value';
  static const String isDefault = 'is_default';
  static const String createdAt = 'created_at';
}

class TransactionColumns {
  TransactionColumns._();

  static const String id = 'id';
  static const String type = 'type';
  static const String amount = 'amount';
  static const String categoryId = 'category_id';
  static const String date = 'date';
  static const String note = 'note';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
}
