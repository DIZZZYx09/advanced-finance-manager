import 'package:flutter_test/flutter_test.dart';
import 'package:advanced_finance_manager/core/utils/csv_exporter.dart';
import 'package:advanced_finance_manager/features/transactions/data/transaction_model.dart';

void main() {
  test('buildTransactionsCsv outputs header and formatted rows', () {
    final txns = [
      const TransactionModel(
        id: 1,
        amount: 15000,
        type: 'income',
        categoryId: 1,
        categoryName: 'Salary',
        description: 'Monthly Pay',
        date: '2026-12-01',
        createdAt: '2026-12-01T10:00:00',
      ),
      const TransactionModel(
        id: 2,
        amount: 4500.5,
        type: 'expense',
        categoryId: 5,
        categoryName: 'Food & Dining',
        description: 'Lunch',
        date: '2026-12-02',
        createdAt: '2026-12-02T13:00:00',
      ),
    ];

    final csv = CsvExporter.buildTransactionsCsv(txns);

    expect(csv, contains('ID,Date,Type,Category,Description,Amount'));
    expect(csv, contains('1,2026-12-01,income,Salary,Monthly Pay,15000.00'));
    expect(csv, contains('2,2026-12-02,expense,Food & Dining,Lunch,4500.50'));
  });
}