import '../../../core/database/database_helper.dart';
import 'category_model.dart';
import 'transaction_model.dart';

class TransactionRepository {
  final DatabaseHelper _dbHelper;

  TransactionRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<List<CategoryModel>> getCategories({String? type}) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'categories',
      where: type != null ? 'type = ?' : null,
      whereArgs: type != null ? [type] : null,
      orderBy: 'name ASC',
    );
    return maps.map(CategoryModel.fromMap).toList();
  }

  Future<int> insertTransaction(TransactionModel transaction) async {
    final db = await _dbHelper.database;
    return db.insert('transactions', transaction.toMap());
  }

  Future<int> updateTransaction(TransactionModel transaction) async {
    final db = await _dbHelper.database;
    return db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    final db = await _dbHelper.database;
    return db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<TransactionModel>> getTransactions({
    String? searchQuery,
    int? categoryId,
    String? type,
    String? startDate,
    String? endDate,
    int? limit,
  }) async {
    final db = await _dbHelper.database;
    final whereClauses = <String>[];
    final whereArgs = <dynamic>[];

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      whereClauses.add('(t.description LIKE ? OR c.name LIKE ?)');
      final pattern = '%${searchQuery.trim()}%';
      whereArgs.addAll([pattern, pattern]);
    }
    if (categoryId != null) {
      whereClauses.add('t.category_id = ?');
      whereArgs.add(categoryId);
    }
    if (type != null) {
      whereClauses.add('t.type = ?');
      whereArgs.add(type);
    }
    if (startDate != null) {
      whereClauses.add('t.date >= ?');
      whereArgs.add(startDate);
    }
    if (endDate != null) {
      whereClauses.add('t.date <= ?');
      whereArgs.add(endDate);
    }

    final whereSql = whereClauses.isNotEmpty ? 'WHERE ${whereClauses.join(' AND ')}' : '';
    final limitSql = limit != null ? 'LIMIT $limit' : '';

    final rows = await db.rawQuery('''
      SELECT t.*, c.name AS category_name, c.icon_key AS category_icon_key, c.color_hex AS category_color_hex
      FROM transactions t
      INNER JOIN categories c ON t.category_id = c.id
      $whereSql
      ORDER BY t.date DESC, t.id DESC
      $limitSql
    ''', whereArgs);

    return rows.map(TransactionModel.fromMap).toList();
  }

  Future<Map<String, double>> getTotalsForMonth(String monthYear) async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery('''
      SELECT type, COALESCE(SUM(amount), 0) AS total
      FROM transactions
      WHERE strftime('%Y-%m', date) = ?
      GROUP BY type
    ''', [monthYear]);

    double income = 0;
    double expense = 0;
    for (final row in rows) {
      if (row['type'] == 'income') income = (row['total'] as num).toDouble();
      if (row['type'] == 'expense') expense = (row['total'] as num).toDouble();
    }
    return {'income': income, 'expense': expense};
  }
}