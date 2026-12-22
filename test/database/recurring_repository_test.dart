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
    final cats = await db.query('categories', where: 'type = ?', whereArgs: ['expense'], limit: 1);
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

    final firstRun = await repo.generateDueTransactions(upToDate: DateTime(2026, 12, 22));
    expect(firstRun, 3); // 20th, 21st, 22nd

    final secondRun = await repo.generateDueTransactions(upToDate: DateTime(2026, 12, 22));
    expect(secondRun, 0); // idempotent: zero duplicates
  });
}