import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:advanced_finance_manager/app.dart';
import 'package:advanced_finance_manager/features/transactions/data/transaction_model.dart';
import 'package:advanced_finance_manager/features/transactions/providers/transaction_providers.dart';

class _FakeTransactionsNotifier extends TransactionsNotifier {
  @override
  Future<List<TransactionModel>> build() async => [];
}

void main() {
  testWidgets('opens the dashboard and navigates to transactions', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          transactionsProvider.overrideWith(_FakeTransactionsNotifier.new),
        ],
        child: const FinanceManagerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsWidgets);

    await tester.tap(find.text('Transactions').last);
    await tester.pumpAndSettle();

    expect(find.text('Transactions'), findsWidgets);
  });
}
