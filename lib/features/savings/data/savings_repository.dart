import '../../../core/database/database_helper.dart';
import 'savings_goal_model.dart';

class SavingsRepository {
  final DatabaseHelper _dbHelper;

  SavingsRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<int> insertGoal(SavingsGoalModel goal) async {
    final db = await _dbHelper.database;
    return db.insert('savings_goals', goal.toMap());
  }

  Future<int> deleteGoal(int id) async {
    final db = await _dbHelper.database;
    return db.delete('savings_goals', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<SavingsGoalModel>> getGoals({bool? completed}) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'savings_goals',
      where: completed != null ? 'is_completed = ?' : null,
      whereArgs: completed != null ? [completed ? 1 : 0] : null,
      orderBy: 'created_at DESC',
    );
    return maps.map(SavingsGoalModel.fromMap).toList();
  }

  Future<void> addContribution({
    required int goalId,
    required double amount,
    required String date,
    String? note,
  }) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.insert('savings_contributions', {
        'goal_id': goalId,
        'amount': amount,
        'date': date,
        'note': note,
      });

      final rows = await txn.query(
        'savings_goals',
        where: 'id = ?',
        whereArgs: [goalId],
      );
      if (rows.isEmpty) return;

      final current = (rows.first['current_amount'] as num).toDouble();
      final target = (rows.first['target_amount'] as num).toDouble();
      final updatedAmount = current + amount;
      final isDone = updatedAmount >= target ? 1 : 0;

      await txn.update(
        'savings_goals',
        {'current_amount': updatedAmount, 'is_completed': isDone},
        where: 'id = ?',
        whereArgs: [goalId],
      );
    });
  }
}