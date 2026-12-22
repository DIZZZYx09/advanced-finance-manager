import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/savings_goal_model.dart';
import '../data/savings_repository.dart';

final savingsRepositoryProvider = Provider<SavingsRepository>((ref) {
  return SavingsRepository();
});

final savingsGoalsProvider = AsyncNotifierProvider<SavingsGoalsNotifier, List<SavingsGoalModel>>(
  SavingsGoalsNotifier.new,
);

class SavingsGoalsNotifier extends AsyncNotifier<List<SavingsGoalModel>> {
  @override
  Future<List<SavingsGoalModel>> build() async {
    return ref.watch(savingsRepositoryProvider).getGoals();
  }

  Future<void> addGoal(SavingsGoalModel goal) async {
    await ref.read(savingsRepositoryProvider).insertGoal(goal);
    ref.invalidateSelf();
  }

  Future<void> deleteGoal(int id) async {
    await ref.read(savingsRepositoryProvider).deleteGoal(id);
    ref.invalidateSelf();
  }

  Future<void> contribute({
    required int goalId,
    required double amount,
    required String date,
    String? note,
  }) async {
    await ref.read(savingsRepositoryProvider).addContribution(
          goalId: goalId,
          amount: amount,
          date: date,
          note: note,
        );
    ref.invalidateSelf();
  }
}