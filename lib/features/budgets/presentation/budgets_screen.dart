import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/budget_progress_bar.dart';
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
    final isDark = theme.brightness == Brightness.dark;
    final budgetsAsync = ref.watch(budgetsProvider);
    final spendingMap = ref.watch(monthlyCategorySpendingProvider);
    final currencySymbol =
        ref.watch(settingsProvider).value?.currencySymbol ?? '₦';

    final tealInk = isDark ? AppColors.darkTealInk : AppColors.lightTealInk;
    final badInk = isDark ? AppColors.darkBad : AppColors.lightBad;
    final badWash = isDark ? AppColors.darkBadWash : AppColors.lightBadWash;
    final warnInk = isDark ? AppColors.darkWarn : AppColors.lightWarn;
    final warnWash = isDark ? AppColors.darkWarnWash : AppColors.lightWarnWash;
    final goodInk = isDark ? AppColors.darkGood : AppColors.lightGood;
    final goodWash = isDark ? AppColors.darkGoodWash : AppColors.lightGoodWash;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Budgets',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.4),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showBudgetFormSheet(context),
        backgroundColor: AppColors.tealAccent,
        foregroundColor: const Color(0xFF041B1A),
        icon: const Icon(Icons.add),
        label: const Text(
          'Set Budget',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: budgetsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => ErrorStateView(
          message: err.toString(),
          onRetry: () => ref.invalidate(budgetsProvider),
        ),
        data: (budgets) {
          if (budgets.isEmpty) {
            return EmptyStateView(
              icon: Icons.pie_chart_outline,
              title: 'No budgets set yet',
              message: 'Create a monthly limit for each spending category to stay on track.',
              actionLabel: 'Set Budget',
              onAction: () => showBudgetFormSheet(context),
            );
          }

          final totalLimit = budgets.fold<double>(
            0,
            (sum, budget) => sum + budget.limitAmount,
          );
          final totalSpent = spendingMap[null] ?? 0;
          final overallRatio = totalLimit > 0 ? totalSpent / totalLimit : 0.0;
          final overallPct = (overallRatio * 100).round();
          final overallOver = totalSpent > totalLimit;
          final overallNear = !overallOver && overallRatio >= 0.8;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    Container(height: 4, color: AppColors.tealAccent),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Overall Monthly Budget',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    'Spent vs Limit',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.hintColor,
                                    ),
                                  ),
                                ],
                              ),
                              StatusBadge(
                                label: overallOver
                                    ? 'Over Budget'
                                    : overallNear
                                    ? 'Near Limit'
                                    : 'On Track',
                                color: overallOver
                                    ? badInk
                                    : overallNear
                                    ? warnInk
                                    : goodInk,
                                backgroundColor: overallOver
                                    ? badWash
                                    : overallNear
                                    ? warnWash
                                    : goodWash,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          RichText(
                            text: TextSpan(
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                              children: [
                                TextSpan(
                                  text: AppFormatters.currency(
                                    totalSpent,
                                    symbol: currencySymbol,
                                  ),
                                ),
                                TextSpan(
                                  text:
                                      ' / ${AppFormatters.currency(totalLimit, symbol: currencySymbol)}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.hintColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          BudgetProgressBar(
                            spent: totalSpent,
                            limit: totalLimit,
                            height: 12,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '$overallPct% used',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.hintColor,
                                ),
                              ),
                              Text(
                                '${AppFormatters.currency((totalLimit - totalSpent).abs(), symbol: currencySymbol)} ${overallOver ? 'over' : 'remaining'}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: overallOver ? badInk : tealInk,
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Category Budgets',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              for (final budget in budgets) ...[
                Builder(
                  builder: (context) {
                    final spent = spendingMap[budget.categoryId] ?? 0;
                    final ratio = budget.limitAmount > 0
                        ? spent / budget.limitAmount
                        : 0.0;
                    final pct = (ratio * 100).round();
                    final isOver = spent > budget.limitAmount;
                    final isNear = !isOver && ratio >= 0.8;
                    final diff = (budget.limitAmount - spent).abs();

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => showBudgetFormSheet(
                          context,
                          existingBudget: budget,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      budget.categoryName ?? 'Category',
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                  StatusBadge(
                                    label: isOver
                                        ? 'Over Budget'
                                        : isNear
                                        ? 'Near Limit'
                                        : 'On Track',
                                    color: isOver
                                        ? badInk
                                        : isNear
                                        ? warnInk
                                        : goodInk,
                                    backgroundColor: isOver
                                        ? badWash
                                        : isNear
                                        ? warnWash
                                        : goodWash,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              BudgetProgressBar(
                                spent: spent,
                                limit: budget.limitAmount,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${AppFormatters.currency(spent, symbol: currencySymbol)} of ${AppFormatters.currency(budget.limitAmount, symbol: currencySymbol)}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.hintColor,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '$pct% used',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.hintColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${AppFormatters.currency(diff, symbol: currencySymbol)} ${isOver ? 'over budget' : 'remaining'}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isOver ? badInk : tealInk,
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
