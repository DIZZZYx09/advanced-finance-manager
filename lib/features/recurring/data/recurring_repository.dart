import '../../../core/database/database_helper.dart';
import '../../../core/utils/formatters.dart';
import 'recurring_rule_model.dart';

class RecurringRepository {
  final DatabaseHelper _dbHelper;

  RecurringRepository({DatabaseHelper? dbHelper})
    : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<int> insertRule(RecurringRuleModel rule) async {
    final db = await _dbHelper.database;
    return db.insert('recurring_rules', rule.toMap());
  }

  Future<int> toggleRuleActive(int id, bool isActive) async {
    final db = await _dbHelper.database;
    return db.update(
      'recurring_rules',
      {'is_active': isActive ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteRule(int id) async {
    final db = await _dbHelper.database;
    return db.delete('recurring_rules', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<RecurringRuleModel>> getRules() async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery('''
      SELECT r.*, c.name AS category_name, c.icon_key AS category_icon_key, c.color_hex AS category_color_hex
      FROM recurring_rules r
      INNER JOIN categories c ON r.category_id = c.id
      ORDER BY r.is_active DESC, r.next_due_date ASC
    ''');
    return rows.map(RecurringRuleModel.fromMap).toList();
  }

  /// Generates all missed transactions for active rules up to [upToDate] (inclusive).
  /// Returns the number of newly inserted transactions.
  Future<int> generateDueTransactions({DateTime? upToDate}) async {
    final db = await _dbHelper.database;
    final targetDate = upToDate ?? DateTime.now();
    final todayIso = AppFormatters.isoDate(targetDate);
    int insertedCount = 0;

    await db.transaction((txn) async {
      final dueRules = await txn.query(
        'recurring_rules',
        where: 'is_active = 1 AND next_due_date <= ?',
        whereArgs: [todayIso],
      );

      for (final row in dueRules) {
        final ruleId = row['id'] as int;
        final interval = row['interval'] as String;
        DateTime nextDue = DateTime.parse(row['next_due_date'] as String);
        final startDate = DateTime.parse(row['start_date'] as String);
        final anchorDay = startDate.day;
        final endOfToday = DateTime(
          targetDate.year,
          targetDate.month,
          targetDate.day,
        );

        while (!nextDue.isAfter(endOfToday)) {
          final dueIso = AppFormatters.isoDate(nextDue);

          // Duplicate guard: skip if this rule already generated a transaction for dueIso.
          final existing = await txn.query(
            'transactions',
            columns: ['id'],
            where: 'recurring_id = ? AND date = ?',
            whereArgs: [ruleId, dueIso],
            limit: 1,
          );

          if (existing.isEmpty) {
            await txn.insert('transactions', {
              'amount': row['amount'],
              'type': row['type'],
              'category_id': row['category_id'],
              'description': row['description'],
              'date': dueIso,
              'recurring_id': ruleId,
              'created_at': DateTime.now().toIso8601String(),
            });
            insertedCount++;
          }

          nextDue = advanceDate(nextDue, interval, anchorDay: anchorDay);
        }

        await txn.update(
          'recurring_rules',
          {'next_due_date': AppFormatters.isoDate(nextDue)},
          where: 'id = ?',
          whereArgs: [ruleId],
        );
      }
    });

    return insertedCount;
  }

  static DateTime advanceDate(
    DateTime date,
    String interval, {
    int? anchorDay,
  }) {
    switch (interval) {
      case 'daily':
        return DateTime(date.year, date.month, date.day + 1);
      case 'weekly':
        return DateTime(date.year, date.month, date.day + 7);
      case 'monthly':
        final nextMonth = DateTime(date.year, date.month + 1, 1);
        final lastDayOfNextMonth = DateTime(
          nextMonth.year,
          nextMonth.month + 1,
          0,
        ).day;
        final desiredDay = anchorDay ?? date.day;
        final clampedDay = desiredDay > lastDayOfNextMonth
            ? lastDayOfNextMonth
            : desiredDay;
        return DateTime(nextMonth.year, nextMonth.month, clampedDay);
      case 'yearly':
        final nextYear = date.year + 1;
        final desiredDay = anchorDay ?? date.day;
        final lastDayOfNextYear = DateTime(nextYear, date.month + 1, 0).day;
        final clampedDay = desiredDay > lastDayOfNextYear
            ? lastDayOfNextYear
            : desiredDay;
        return DateTime(nextYear, date.month, clampedDay);
      default:
        return DateTime(date.year, date.month + 1, date.day);
    }
  }
}
