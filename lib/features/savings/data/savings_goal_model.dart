class SavingsGoalModel {
  final int? id;
  final String title;
  final double targetAmount;
  final double currentAmount;
  final String? targetDate;
  final bool isCompleted;
  final String createdAt;

  const SavingsGoalModel({
    this.id,
    required this.title,
    required this.targetAmount,
    this.currentAmount = 0,
    this.targetDate,
    this.isCompleted = false,
    required this.createdAt,
  });

  double get progress => targetAmount <= 0 ? 0 : (currentAmount / targetAmount).clamp(0.0, 1.0);

  factory SavingsGoalModel.fromMap(Map<String, dynamic> map) {
    return SavingsGoalModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      targetAmount: (map['target_amount'] as num).toDouble(),
      currentAmount: (map['current_amount'] as num).toDouble(),
      targetDate: map['target_date'] as String?,
      isCompleted: (map['is_completed'] as int) == 1,
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'target_amount': targetAmount,
      'current_amount': currentAmount,
      'target_date': targetDate,
      'is_completed': isCompleted ? 1 : 0,
      'created_at': createdAt,
    };
  }
}