import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:advanced_finance_manager/core/database/database_helper.dart';
import 'package:advanced_finance_manager/features/transactions/data/transaction_model.dart';
import 'package:advanced_finance_manager/features/transactions/data/transaction_repository.dart';

void main() {
  late Database db;
  late TransactionRepository repository;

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
    repository = TransactionRepository();
  });

  tearDown(() async {
    await db.close();
  });

  test('seeds default categories and supports transaction CRUD', () async {
    final categories = await repository.getCategories(type: 'expense');
    expect(categories, isNotEmpty);

    final id = await repository.insertTransaction(
      TransactionModel(
        amount: 4500,
        type: 'expense',
        categoryId: categories.first.id!,
        description: 'Lunch',
        date: '2026-12-21',
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    expect(id, greaterThan(0));

    final fetched = await repository.getTransactions(searchQuery: 'Lunch');
    expect(fetched.length, 1);
    expect(fetched.first.amount, 4500);
    expect(fetched.first.categoryName, categories.first.name);

    final totals = await repository.getTotalsForMonth('2026-12');
    expect(totals['expense'], 4500);
    expect(totals['income'], 0);

    await repository.deleteTransaction(id);
    final afterDelete = await repository.getTransactions();
    expect(afterDelete, isEmpty);
  });
}