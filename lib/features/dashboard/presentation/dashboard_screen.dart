import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/animated_amount_text.dart';
import '../../../core/widgets/budget_progress_bar.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/error_state_view.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/summary_metric_card.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../budgets/providers/budget_providers.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../settings/providers/settings_providers.dart';
import '../../transactions/presentation/transaction_form_sheet.dart';
import '../../transactions/providers/transaction_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final txnsAsync = ref.watch(transactionsProvider);
    final summary = ref.watch(monthlySummaryProvider);
    final budgetsAsync = ref.watch(budgetsProvider);
    final spendingMap = ref.watch(monthlyCategorySpendingProvider);
    final currencySymbol = ref.watch(settingsProvider).when(
          data: (settings) => settings.currencySymbol,
          loading: () => '₦',
          error: (_, _) => '₦',
        );

    final income = summary['income'] ?? 0;
    final expense = summary['expense'] ?? 0;
    final balance = summary['balance'] ?? 0;
    final savingsRate = income > 0 ? (((income - expense) / income) * 100).clamp(-999.0, 100.0) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTransactionFormSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Quick Add'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(transactionsProvider);
          ref.invalidate(budgetsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            // 1. Gradient Hero Balance Card
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF0F766E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.slateNavy.withValues(alpha: 0.25),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Available Balance',
                        style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
                      ),
                      if (income > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${savingsRate >= 0 ? '+' : ''}${savingsRate.toStringAsFixed(0)}% saved',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: AnimatedAmountText(
                      amount: balance,
                      currencySymbol: currencySymbol,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.account_balance_wallet_outlined, size: 15, color: Colors.white60),
                      const SizedBox(width: 6),
                      Text(
                        'Live from SQLite ledger',
                        style: theme.textTheme.labelSmall?.copyWith(color: Colors.white60),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // 2. Income & Expense Summary Row
            Row(
              children: [
                Expanded(
                  child: SummaryMetricCard(
                    label: 'Total Income',
                    value: AppFormatters.currency(income, symbol: currencySymbol),
                    icon: Icons.arrow_upward,
                    iconColor: AppColors.incomeGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SummaryMetricCard(
                    label: 'Total Expenses',
                    value: AppFormatters.currency(expense, symbol: currencySymbol),
                    icon: Icons.arrow_downward,
                    iconColor: AppColors.expenseRed,
                  ),
                ),
              ],
            ),

            // 3. Budget Health Snapshot (if any budget exists)
            budgetsAsync.maybeWhen(
              data: (budgets) {
                if (budgets.isEmpty) return const SizedBox.shrink();
                final topBudget = budgets.first;
                final spent = spendingMap[topBudget.categoryId] ?? 0;
                final ratio = topBudget.limitAmount > 0 ? spent / topBudget.limitAmount : 0.0;
                final isExceeded = ratio >= 1.0;
                final isWarning = ratio >= 0.8 && ratio < 1.0;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Text(
                      'Budget Health',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    topBudget.categoryName ?? 'Overall Monthly Budget',
                                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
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
                              ],
                            ),
                            const SizedBox(height: 10),
                            BudgetProgressBar(spent: spent, limit: topBudget.limitAmount, height: 10),
                            const SizedBox(height: 8),
                            Text(
                              '${AppFormatters.currency(spent, symbol: currencySymbol)} spent of ${AppFormatters.currency(topBudget.limitAmount, symbol: currencySymbol)}',
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
              orElse: () => const SizedBox.shrink(),
            ),

            const SizedBox(height: 22),

            // 4. Recent Transactions
            Text(
              'Recent Transactions',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Card(
              child: txnsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, _) => ErrorStateView(
                  message: err.toString(),
                  onRetry: () => ref.invalidate(transactionsProvider),
                ),
                data: (txns) {
                  if (txns.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: EmptyStateView(
                        icon: Icons.account_balance_wallet_outlined,
                        title: 'No activity yet',
                        message: 'Tap Quick Add to log your first income or expense.',
                      ),
                    );
                  }
                  final recent = txns.take(5).toList();
                  return Column(
                    children: [
                      for (int i = 0; i < recent.length; i++) ...[
                        TransactionTile(
                          transaction: recent[i],
                          currencySymbol: currencySymbol,
                          onTap: () => showTransactionFormSheet(context, existingTransaction: recent[i]),
                        ),
                        if (i < recent.length - 1) const Divider(height: 1, indent: 72),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}