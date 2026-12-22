class RecurringRuleModel {
  final int? id;
  final double amount;
  final String type; // 'income' or 'expense'
  final int categoryId;
  final String? categoryName;
  final String? categoryIconKey;
  final String? categoryColorHex;
  final String description;
  final String interval; // 'daily', 'weekly', 'monthly', 'yearly'
  final String startDate; // ISO yyyy-MM-dd
  final String nextDueDate; // ISO yyyy-MM-dd
  final bool isActive;

  const RecurringRuleModel({
    this.id,
    required this.amount,
    required this.type,
    required this.categoryId,
    this.categoryName,
    this.categoryIconKey,
    this.categoryColorHex,
    required this.description,
    required this.interval,
    required this.startDate,
    required this.nextDueDate,
    this.isActive = true,
  });

  bool get isIncome => type == 'income';

  factory RecurringRuleModel.fromMap(Map<String, dynamic> map) {
    return RecurringRuleModel(
      id: map['id'] as int?,
      amount: (map['amount'] as num).toDouble(),
      type: map['type'] as String,
      categoryId: map['category_id'] as int,
      categoryName: map['category_name'] as String?,
      categoryIconKey: map['category_icon_key'] as String?,
      categoryColorHex: map['category_color_hex'] as String?,
      description: map['description'] as String,
      interval: map['interval'] as String,
      startDate: map['start_date'] as String,
      nextDueDate: map['next_due_date'] as String,
      isActive: (map['is_active'] as int) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'amount': amount,
      'type': type,
      'category_id': categoryId,
      'description': description,
      'interval': interval,
      'start_date': startDate,
      'next_due_date': nextDueDate,
      'is_active': isActive ? 1 : 0,
    };
  }
}