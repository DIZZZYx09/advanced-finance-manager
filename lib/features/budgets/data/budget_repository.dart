import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import 'budget_model.dart';

class BudgetRepository {
  final DatabaseHelper _dbHelper;

  BudgetRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<int> upsertBudget(BudgetModel budget) async {
    final db = await _dbHelper.database;
    return db.insert(
      'budgets',
      budget.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> deleteBudget(int id) async {
    final db = await _dbHelper.database;
    return db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<BudgetModel>> getBudgetsForMonth(String monthYear) async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery('''
      SELECT b.*, c.name AS category_name
      FROM budgets b
      LEFT JOIN categories c ON b.category_id = c.id
      WHERE b.month_year = ?
      ORDER BY b.category_id IS NOT NULL, c.name ASC
    ''', [monthYear]);
    return rows.map(BudgetModel.fromMap).toList();
  }
}