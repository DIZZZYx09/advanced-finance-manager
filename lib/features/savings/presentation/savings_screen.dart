import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/confirm_action_dialog.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/error_state_view.dart';
import '../../../core/widgets/status_badge.dart';
import '../../settings/providers/settings_providers.dart';
import '../data/savings_goal_model.dart';
import '../providers/savings_providers.dart';
import 'savings_goal_form_sheet.dart';

class SavingsScreen extends ConsumerStatefulWidget {
  const SavingsScreen({super.key});

  @override
  ConsumerState<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends ConsumerState<SavingsScreen> {
  bool _showCompleted = false;

  Future<void> _showContributeDialog(SavingsGoalModel goal, String currencySymbol) async {
    final formKey = GlobalKey<FormState>();
    final amountController = TextEditingController();
    final presets = [1000, 5000, 10000];

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Contribute to ${goal.title}'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Amount', prefixText: '$currencySymbol '),
                validator: AppValidators.positiveAmount,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: presets
                    .map(
                      (p) => ActionChip(
                        label: Text('+$p'),
                        onPressed: () => amountController.text = p.toString(),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.of(context).pop(true);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (saved == true && goal.id != null) {
      final amount = double.parse(amountController.text.trim().replaceAll(',', ''));
      await ref.read(savingsGoalsProvider.notifier).contribute(
            goalId: goal.id!,
            amount: amount,
            date: AppFormatters.isoDate(DateTime.now()),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added ${AppFormatters.currency(amount, symbol: currencySymbol)} to ${goal.title}')),
        );
      }
    }
    amountController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final goalsAsync = ref.watch(savingsGoalsProvider);
    final settingsAsync = ref.watch(settingsProvider);
    final currencySymbol = settingsAsync.when(
      data: (settings) => settings.currencySymbol,
      loading: () => '₦',
      error: (_, _) => '₦',
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Savings Goals')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showSavingsGoalFormSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('New Goal'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Active')),
                ButtonSegment(value: true, label: Text('Completed')),
              ],
              selected: {_showCompleted},
              onSelectionChanged: (s) => setState(() => _showCompleted = s.first),
            ),
          ),
          Expanded(
            child: goalsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => ErrorStateView(
                message: err.toString(),
                onRetry: () => ref.invalidate(savingsGoalsProvider),
              ),
              data: (allGoals) {
                final goals = allGoals.where((g) => g.isCompleted == _showCompleted).toList();
                if (goals.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.savings_outlined,
                    title: _showCompleted ? 'No completed goals yet' : 'No active savings goals',
                    message: _showCompleted
                        ? 'Keep contributing to your active goals to celebrate milestones here.'
                        : 'Create a goal and track every contribution toward it.',
                    actionLabel: _showCompleted ? null : 'Create Goal',
                    onAction: _showCompleted ? null : () => showSavingsGoalFormSheet(context),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: goals.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final goal = goals[index];
                    final percent = (goal.progress * 100).toStringAsFixed(0);
                    final remaining = (goal.targetAmount - goal.currentAmount).clamp(0.0, double.infinity);

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(goal.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                                ),
                                StatusBadge(
                                  label: goal.isCompleted ? 'Completed' : '$percent%',
                                  color: goal.isCompleted ? AppColors.incomeGreen : AppColors.tealAccent,
                                  icon: goal.isCompleted ? Icons.check_circle_outline : null,
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 20),
                                  onPressed: () async {
                                    final ok = await showConfirmActionDialog(
                                      context,
                                      title: 'Delete Goal',
                                      message: 'Delete "${goal.title}" and its contribution history?',
                                    );
                                    if (ok && goal.id != null) {
                                      ref.read(savingsGoalsProvider.notifier).deleteGoal(goal.id!);
                                    }
                                  },
                                ),
                              ],
                            ),
                            if (goal.targetDate != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Target date: ${goal.targetDate}',
                                style: theme.textTheme.labelSmall?.copyWith(color: theme.hintColor),
                              ),
                            ],
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: goal.progress,
                                minHeight: 10,
                                backgroundColor: theme.dividerColor.withValues(alpha: 0.25),
                                valueColor: AlwaysStoppedAnimation(
                                  goal.isCompleted ? AppColors.incomeGreen : AppColors.tealAccent,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${AppFormatters.currency(goal.currentAmount, symbol: currencySymbol)} / ${AppFormatters.currency(goal.targetAmount, symbol: currencySymbol)}',
                                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                    if (!goal.isCompleted)
                                      Text(
                                        '${AppFormatters.currency(remaining, symbol: currencySymbol)} left to go',
                                        style: theme.textTheme.labelSmall?.copyWith(color: theme.hintColor),
                                      ),
                                  ],
                                ),
                                if (!goal.isCompleted)
                                  FilledButton.tonalIcon(
                                    onPressed: () => _showContributeDialog(goal, currencySymbol),
                                    icon: const Icon(Icons.add, size: 16),
                                    label: const Text('Contribute'),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}