import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/utils/formatters.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../data/budget_model.dart';
import '../data/budget_repository.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepository();
});

final selectedBudgetMonthProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month);
});

final budgetsProvider =
    AsyncNotifierProvider<BudgetsNotifier, List<BudgetModel>>(
      BudgetsNotifier.new,
    );

class BudgetsNotifier extends AsyncNotifier<List<BudgetModel>> {
  @override
  Future<List<BudgetModel>> build() async {
    final repo = ref.watch(budgetRepositoryProvider);
    final month = ref.watch(selectedBudgetMonthProvider);
    return repo.getBudgetsForMonth(AppFormatters.monthYearKey(month));
  }

  Future<void> saveBudget(BudgetModel budget) async {
    final repo = ref.read(budgetRepositoryProvider);
    await repo.upsertBudget(budget);
    ref.invalidateSelf();
  }

  Future<void> deleteBudget(int id) async {
    final repo = ref.read(budgetRepositoryProvider);
    await repo.deleteBudget(id);
    ref.invalidateSelf();
  }
}

/// Calculates total spending per category for the currently selected budget month.
final monthlyCategorySpendingProvider = Provider<Map<int?, double>>((ref) {
  final month = ref.watch(selectedBudgetMonthProvider);
  final monthKey = AppFormatters.monthYearKey(month);
  final txns = ref.watch(transactionsProvider).value ?? [];

  double overallSpent = 0;
  final Map<int?, double> byCategory = {};

  for (final txn in txns) {
    if (!txn.isIncome && txn.date.startsWith(monthKey)) {
      overallSpent += txn.amount;
      byCategory[txn.categoryId] =
          (byCategory[txn.categoryId] ?? 0) + txn.amount;
    }
  }

  byCategory[null] = overallSpent;
  return byCategory;
});
