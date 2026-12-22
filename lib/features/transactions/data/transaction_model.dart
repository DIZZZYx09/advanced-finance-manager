class TransactionModel {
  final int? id;
  final double amount;
  final String type; // 'income' or 'expense'
  final int categoryId;
  final String? categoryName;
  final String? categoryIconKey;
  final String? categoryColorHex;
  final String description;
  final String date; // ISO-8601 yyyy-MM-dd
  final int? recurringId;
  final String createdAt;

  const TransactionModel({
    this.id,
    required this.amount,
    required this.type,
    required this.categoryId,
    this.categoryName,
    this.categoryIconKey,
    this.categoryColorHex,
    required this.description,
    required this.date,
    this.recurringId,
    required this.createdAt,
  });

  bool get isIncome => type == 'income';

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      amount: (map['amount'] as num).toDouble(),
      type: map['type'] as String,
      categoryId: map['category_id'] as int,
      categoryName: map['category_name'] as String?,
      categoryIconKey: map['category_icon_key'] as String?,
      categoryColorHex: map['category_color_hex'] as String?,
      description: map['description'] as String,
      date: map['date'] as String,
      recurringId: map['recurring_id'] as int?,
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'amount': amount,
      'type': type,
      'category_id': categoryId,
      'description': description,
      'date': date,
      'recurring_id': recurringId,
      'created_at': createdAt,
    };
  }

  TransactionModel copyWith({
    int? id,
    double? amount,
    String? type,
    int? categoryId,
    String? description,
    String? date,
    int? recurringId,
    String? createdAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName,
      categoryIconKey: categoryIconKey,
      categoryColorHex: categoryColorHex,
      description: description ?? this.description,
      date: date ?? this.date,
      recurringId: recurringId ?? this.recurringId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}