import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../data/category_model.dart';
import '../data/transaction_model.dart';
import '../data/transaction_repository.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository();
});

final categoriesProvider = FutureProvider.family<List<CategoryModel>, String?>((
  ref,
  type,
) async {
  final repo = ref.watch(transactionRepositoryProvider);
  return repo.getCategories(type: type);
});

final transactionSearchProvider = StateProvider<String>((ref) => '');
final transactionTypeFilterProvider = StateProvider<String?>((ref) => null);

final transactionsProvider =
    AsyncNotifierProvider<TransactionsNotifier, List<TransactionModel>>(
      TransactionsNotifier.new,
    );

class TransactionsNotifier extends AsyncNotifier<List<TransactionModel>> {
  @override
  Future<List<TransactionModel>> build() async {
    final repo = ref.watch(transactionRepositoryProvider);
    final search = ref.watch(transactionSearchProvider);
    final typeFilter = ref.watch(transactionTypeFilterProvider);

    return repo.getTransactions(searchQuery: search, type: typeFilter);
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    final repo = ref.read(transactionRepositoryProvider);
    await repo.insertTransaction(transaction);
    ref.invalidateSelf();
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    final repo = ref.read(transactionRepositoryProvider);
    await repo.updateTransaction(transaction);
    ref.invalidateSelf();
  }

  Future<void> deleteTransaction(int id) async {
    final repo = ref.read(transactionRepositoryProvider);
    await repo.deleteTransaction(id);
    ref.invalidateSelf();
  }
}

final monthlySummaryProvider = Provider<Map<String, double>>((ref) {
  final asyncTxns = ref.watch(transactionsProvider);
  final txns = asyncTxns.value ?? [];

  double totalIncome = 0;
  double totalExpense = 0;

  for (final txn in txns) {
    if (txn.isIncome) {
      totalIncome += txn.amount;
    } else {
      totalExpense += txn.amount;
    }
  }

  return {
    'income': totalIncome,
    'expense': totalExpense,
    'balance': totalIncome - totalExpense,
  };
});
