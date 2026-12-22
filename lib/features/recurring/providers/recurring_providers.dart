import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../data/recurring_repository.dart';
import '../data/recurring_rule_model.dart';

final recurringRepositoryProvider = Provider<RecurringRepository>((ref) {
  return RecurringRepository();
});

final recurringRulesProvider = AsyncNotifierProvider<RecurringRulesNotifier, List<RecurringRuleModel>>(
  RecurringRulesNotifier.new,
);

class RecurringRulesNotifier extends AsyncNotifier<List<RecurringRuleModel>> {
  @override
  Future<List<RecurringRuleModel>> build() async {
    return ref.watch(recurringRepositoryProvider).getRules();
  }

  Future<void> addRule(RecurringRuleModel rule) async {
    final repo = ref.read(recurringRepositoryProvider);
    await repo.insertRule(rule);
    await repo.generateDueTransactions();
    ref.invalidateSelf();
    ref.invalidate(transactionsProvider);
  }

  Future<void> toggleRule(int id, bool isActive) async {
    final repo = ref.read(recurringRepositoryProvider);
    await repo.toggleRuleActive(id, isActive);
    ref.invalidateSelf();
  }

  Future<void> deleteRule(int id) async {
    final repo = ref.read(recurringRepositoryProvider);
    await repo.deleteRule(id);
    ref.invalidateSelf();
  }

  Future<int> runCatchUp() async {
    final count = await ref.read(recurringRepositoryProvider).generateDueTransactions();
    if (count > 0) {
      ref.invalidateSelf();
      ref.invalidate(transactionsProvider);
    }
    return count;
  }
}