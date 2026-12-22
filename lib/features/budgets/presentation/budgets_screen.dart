import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/budget_progress_bar.dart';
import '../../../core/widgets/confirm_action_dialog.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/error_state_view.dart';
import '../../../core/widgets/status_badge.dart';
import '../../settings/providers/settings_providers.dart';
import '../providers/budget_providers.dart';
import 'budget_form_sheet.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final selectedMonth = ref.watch(selectedBudgetMonthProvider);
    final budgetsAsync = ref.watch(budgetsProvider);
    final spendingMap = ref.watch(monthlyCategorySpendingProvider);
    final currencySymbol = ref.watch(settingsProvider).value?.currencySymbol ?? '₦';

    return Scaffold(
      appBar: AppBar(title: const Text('Budgets')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showBudgetFormSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Set Budget'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    ref.read(selectedBudgetMonthProvider.notifier).state =
                        DateTime(selectedMonth.year, selectedMonth.month - 1);
                  },
                ),
                Text(
                  AppFormatters.monthYearLabel(selectedMonth),
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    ref.read(selectedBudgetMonthProvider.notifier).state =
                        DateTime(selectedMonth.year, selectedMonth.month + 1);
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: budgetsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => ErrorStateView(
                message: err.toString(),
                onRetry: () => ref.invalidate(budgetsProvider),
              ),
              data: (budgets) {
                if (budgets.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.pie_chart_outline,
                    title: 'No budgets for this month',
                    message: 'Set an overall or category spending limit to stay on track.',
                    actionLabel: 'Set Budget',
                    onAction: () => showBudgetFormSheet(context),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: budgets.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final budget = budgets[index];
                    final spent = spendingMap[budget.categoryId] ?? 0;
                    final remaining = budget.limitAmount - spent;
                    final ratio = budget.limitAmount <= 0 ? 0.0 : (spent / budget.limitAmount);
                    final isExceeded = ratio >= 1.0;
                    final isWarning = ratio >= 0.8 && ratio < 1.0;

                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => showBudgetFormSheet(context, existingBudget: budget),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      budget.categoryName ?? 'Overall Monthly Budget',
                                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  StatusBadge(
                                    label: isExceeded
                                        ? 'Over Budget'
                                        : (isWarning ? 'Near Limit' : 'On Track'),
                                    color: isExceeded
                                        ? AppColors.exceededCrimson
                                        : (isWarning ? AppColors.warningAmber : AppColors.incomeGreen),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 20),
                                    onPressed: () async {
                                      final confirm = await showConfirmActionDialog(
                                        context,
                                        title: 'Delete Budget',
                                        message: 'Remove this budget limit?',
                                      );
                                      if (confirm && budget.id != null) {
                                        ref.read(budgetsProvider.notifier).deleteBudget(budget.id!);
                                      }
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              BudgetProgressBar(spent: spent, limit: budget.limitAmount, height: 10),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Spent: ${AppFormatters.currency(spent, symbol: currencySymbol)}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  Text(
                                    isExceeded
                                        ? 'Over by ${AppFormatters.currency(remaining.abs(), symbol: currencySymbol)}'
                                        : 'Left: ${AppFormatters.currency(remaining, symbol: currencySymbol)}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: isExceeded ? AppColors.exceededCrimson : AppColors.incomeGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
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