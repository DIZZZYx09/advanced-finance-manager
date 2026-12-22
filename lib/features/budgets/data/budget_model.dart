class BudgetModel {
  final int? id;
  final int? categoryId; // null = overall monthly budget
  final String? categoryName;
  final String monthYear; // yyyy-MM
  final double limitAmount;

  const BudgetModel({
    this.id,
    this.categoryId,
    this.categoryName,
    required this.monthYear,
    required this.limitAmount,
  });

  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id'] as int?,
      categoryId: map['category_id'] as int?,
      categoryName: map['category_name'] as String?,
      monthYear: map['month_year'] as String,
      limitAmount: (map['limit_amount'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'category_id': categoryId,
      'month_year': monthYear,
      'limit_amount': limitAmount,
    };
  }
}