import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:advanced_finance_manager/core/database/database_helper.dart';
import 'package:advanced_finance_manager/features/recurring/data/recurring_repository.dart';
import 'package:advanced_finance_manager/features/recurring/data/recurring_rule_model.dart';

void main() {
  late Database db;
  late RecurringRepository repo;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await databaseFactory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) async {
          await DatabaseHelper.createTables(db);
          await DatabaseHelper.seedDefaultCategories(db);
        },
      ),
    );
    DatabaseHelper.setTestDatabase(db);
    repo = RecurringRepository();
  });

  tearDown(() async {
    await db.close();
  });

  test('generateDueTransactions catches up without duplicates', () async {
    final cats = await db.query(
      'categories',
      where: 'type = ?',
      whereArgs: ['expense'],
      limit: 1,
    );
    final categoryId = cats.first['id'] as int;

    await repo.insertRule(
      RecurringRuleModel(
        amount: 2000,
        type: 'expense',
        categoryId: categoryId,
        description: 'Daily Transport',
        interval: 'daily',
        startDate: '2026-12-20',
        nextDueDate: '2026-12-20',
      ),
    );

    final firstRun = await repo.generateDueTransactions(
      upToDate: DateTime(2026, 12, 22),
    );
    expect(firstRun, 3); // 20th, 21st, 22nd

    final secondRun = await repo.generateDueTransactions(
      upToDate: DateTime(2026, 12, 22),
    );
    expect(secondRun, 0); // idempotent: zero duplicates
  });

  test('monthly rule starting on the 31st preserves the anchor across month boundaries', () async {
    final cats = await db.query(
      'categories',
      where: 'type = ?',
      whereArgs: ['expense'],
      limit: 1,
    );
    final categoryId = cats.first['id'] as int;

    await repo.insertRule(
      RecurringRuleModel(
        amount: 100,
        type: 'expense',
        categoryId: categoryId,
        description: 'Month-end 31st',
        interval: 'monthly',
        startDate: '2026-01-31',
        nextDueDate: '2026-01-31',
      ),
    );

    final inserted = await repo.generateDueTransactions(
      upToDate: DateTime(2026, 5, 31),
    );
    expect(inserted, 5);

    final transactions = await db.query(
      'transactions',
      where: 'recurring_id IS NOT NULL',
      orderBy: 'date ASC',
    );
    expect(transactions.map((row) => row['date']).toList(), [
      '2026-01-31',
      '2026-02-28',
      '2026-03-31',
      '2026-04-30',
      '2026-05-31',
    ]);

    final rules = await db.query('recurring_rules');
    expect(rules.single['next_due_date'], '2026-06-30');
  });

  test('leap-day yearly rule advances safely', () async {
    final cats = await db.query(
      'categories',
      where: 'type = ?',
      whereArgs: ['income'],
      limit: 1,
    );
    final categoryId = cats.first['id'] as int;

    await repo.insertRule(
      RecurringRuleModel(
        amount: 500,
        type: 'income',
        categoryId: categoryId,
        description: 'Leap day',
        interval: 'yearly',
        startDate: '2024-02-29',
        nextDueDate: '2024-02-29',
      ),
    );

    final inserted = await repo.generateDueTransactions(
      upToDate: DateTime(2028, 2, 29),
    );
    expect(inserted, 5);

    final transactions = await db.query(
      'transactions',
      where: 'recurring_id IS NOT NULL',
      orderBy: 'date ASC',
    );
    expect(transactions.map((row) => row['date']).toList(), [
      '2024-02-29',
      '2025-02-28',
      '2026-02-28',
      '2027-02-28',
      '2028-02-29',
    ]);
  });
}
