import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/animated_amount_text.dart';
import '../../../core/widgets/budget_progress_bar.dart';
import '../../../core/widgets/hero_wave_painter.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../budgets/data/budget_model.dart';
import '../../budgets/providers/budget_providers.dart';
import '../../recurring/presentation/recurring_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../settings/providers/settings_providers.dart';
import '../../transactions/presentation/transaction_form_sheet.dart';
import '../../transactions/providers/transaction_providers.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const DashboardScreen({super.key, this.onNavigateTab});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _hideBalance = false;

  BudgetModel? _pickUrgentBudget(
    List<BudgetModel> budgets,
    Map<int?, double> spendingMap,
  ) {
    if (budgets.isEmpty) return null;
    final sorted = [...budgets]
      ..sort((a, b) {
        final ratioA = a.limitAmount > 0
            ? (spendingMap[a.categoryId] ?? 0) / a.limitAmount
            : 0.0;
        final ratioB = b.limitAmount > 0
            ? (spendingMap[b.categoryId] ?? 0) / b.limitAmount
            : 0.0;
        return ratioB.compareTo(ratioA);
      });
    return sorted.first;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final summary = ref.watch(monthlySummaryProvider);
    final txnsAsync = ref.watch(transactionsProvider);
    final budgetsAsync = ref.watch(budgetsProvider);
    final spendingMap = ref.watch(monthlyCategorySpendingProvider);
    final currencySymbol =
        ref.watch(settingsProvider).value?.currencySymbol ?? '₦';

    final income = summary['income'] ?? 0;
    final expense = summary['expense'] ?? 0;
    final balance = summary['balance'] ?? 0;
    final savingsRate = income > 0
        ? ((balance / income) * 100).round().clamp(0, 100)
        : 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dashboard',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.4),
        ),
        actions: [
          IconButton(
            tooltip: 'Recurring Rules',
            icon: const Icon(Icons.repeat),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const RecurringScreen())),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTransactionFormSheet(context),
        backgroundColor: AppColors.tealAccent,
        foregroundColor: const Color(0xFF041B1A),
        icon: const Icon(Icons.add),
        label: const Text(
          'Quick Add',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(transactionsProvider);
          ref.invalidate(budgetsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                constraints: const BoxConstraints(minHeight: 168),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0F172A),
                      Color(0xFF1E293B),
                      Color(0xFF0F766E),
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      left: 60,
                      child: CustomPaint(painter: HeroWavePainter()),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total Available Balance',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF153E43),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.heroWaveMint.withValues(
                                      alpha: 0.28,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.north_east,
                                      size: 12,
                                      color: Color(0xFFB5F5E6),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '+$savingsRate% saved',
                                      style: const TextStyle(
                                        color: Color(0xFFB5F5E6),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: _hideBalance
                                      ? Text(
                                          '$currencySymbol ••••••',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 32,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 1.5,
                                          ),
                                        )
                                      : AnimatedAmountText(
                                          amount: balance,
                                          currencySymbol: currencySymbol,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 32,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -0.8,
                                            fontFeatures: [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                ),
                              ),
                              IconButton(
                                tooltip: _hideBalance
                                    ? 'Show balance'
                                    : 'Hide balance',
                                onPressed: () => setState(
                                  () => _hideBalance = !_hideBalance,
                                ),
                                icon: Icon(
                                  _hideBalance
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF77E2C7),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF77E2C7)
                                          .withValues(alpha: 0.35),
                                      blurRadius: 6,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Live from SQLite ledger',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontWeight: FontWeight.w500,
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
            ),
            const SizedBox(height: 16),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Actions',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _QuickActionButton(
                          label: 'Add Income',
                          icon: Icons.south_west,
                          iconColor: isDark
                              ? AppColors.darkGood
                              : AppColors.lightGood,
                          bgColor: isDark
                              ? AppColors.darkGoodWash
                              : AppColors.lightGoodWash,
                          onTap: () => showTransactionFormSheet(
                            context,
                            initialType: 'income',
                          ),
                        ),
                        _QuickActionButton(
                          label: 'Add Expense',
                          icon: Icons.north_east,
                          iconColor: isDark
                              ? AppColors.darkBad
                              : AppColors.lightBad,
                          bgColor: isDark
                              ? AppColors.darkBadWash
                              : AppColors.lightBadWash,
                          onTap: () => showTransactionFormSheet(
                            context,
                            initialType: 'expense',
                          ),
                        ),
                        _QuickActionButton(
                          label: 'Budgets',
                          icon: Icons.calendar_today_outlined,
                          iconColor: isDark
                              ? AppColors.darkBlueInk
                              : AppColors.lightBlueInk,
                          bgColor: isDark
                              ? AppColors.darkBlueWash
                              : AppColors.lightBlueWash,
                          onTap: () => widget.onNavigateTab?.call(2),
                        ),
                        _QuickActionButton(
                          label: 'Recurring',
                          icon: Icons.repeat,
                          iconColor: isDark
                              ? AppColors.darkVioletInk
                              : AppColors.lightVioletInk,
                          bgColor: isDark
                              ? AppColors.darkVioletWash
                              : AppColors.lightVioletWash,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RecurringScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _DashboardMetricCard(
                    title: 'Total Income',
                    amount: income,
                    currencySymbol: currencySymbol,
                    icon: Icons.south_west,
                    iconColor: isDark
                        ? AppColors.darkGood
                        : AppColors.lightGood,
                    bgColor: isDark
                        ? AppColors.darkGoodWash
                        : AppColors.lightGoodWash,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DashboardMetricCard(
                    title: 'Total Expenses',
                    amount: expense,
                    currencySymbol: currencySymbol,
                    icon: Icons.north_east,
                    iconColor: isDark ? AppColors.darkBad : AppColors.lightBad,
                    bgColor: isDark
                        ? AppColors.darkBadWash
                        : AppColors.lightBadWash,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            budgetsAsync.maybeWhen(
              data: (budgets) {
                final urgent = _pickUrgentBudget(budgets, spendingMap);
                if (urgent == null) return const SizedBox.shrink();

                final spent = spendingMap[urgent.categoryId] ?? 0;
                final ratio = urgent.limitAmount > 0
                    ? spent / urgent.limitAmount
                    : 0.0;
                final pct = (ratio * 100).round();
                final isOver = spent > urgent.limitAmount;
                final isNear = !isOver && ratio >= 0.8;

                final badgeColor = isOver
                    ? (isDark ? AppColors.darkBad : AppColors.lightBad)
                    : isNear
                    ? (isDark ? AppColors.darkWarn : AppColors.lightWarn)
                    : (isDark ? AppColors.darkGood : AppColors.lightGood);
                final badgeBg = isOver
                    ? (isDark ? AppColors.darkBadWash : AppColors.lightBadWash)
                    : isNear
                    ? (isDark
                          ? AppColors.darkWarnWash
                          : AppColors.lightWarnWash)
                    : (isDark
                          ? AppColors.darkGoodWash
                          : AppColors.lightGoodWash);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Budget Health',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => widget.onNavigateTab?.call(2),
                                iconAlignment: IconAlignment.end,
                                icon: const Icon(Icons.chevron_right, size: 16),
                                label: const Text('View budgets'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  urgent.categoryName ??
                                      'Overall Monthly Budget',
                                  style: theme.textTheme.titleSmall?.copyWith(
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
                                color: badgeColor,
                                backgroundColor: badgeBg,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          BudgetProgressBar(
                            spent: spent,
                            limit: urgent.limitAmount,
                            height: 10,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${AppFormatters.currency(spent, symbol: currencySymbol)} of ${AppFormatters.currency(urgent.limitAmount, symbol: currencySymbol)}',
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
                  ),
                );
              },
              orElse: () => const SizedBox.shrink(),
            ),

            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Transactions',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => widget.onNavigateTab?.call(1),
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(Icons.arrow_forward, size: 15),
                          label: const Text('View all'),
                        ),
                      ],
                    ),
                    txnsAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (e, _) => Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text('Error loading transactions: $e'),
                      ),
                      data: (txns) {
                        if (txns.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              'No transactions yet.',
                              style: TextStyle(color: theme.hintColor),
                            ),
                          );
                        }
                        final recent = txns.take(4).toList();
                        return Column(
                          children: [
                            for (int i = 0; i < recent.length; i++) ...[
                              TransactionTile(
                                transaction: recent[i],
                                currencySymbol: currencySymbol,
                                onTap: () => widget.onNavigateTab?.call(1),
                              ),
                              if (i < recent.length - 1)
                                const Divider(height: 1),
                            ],
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardMetricCard extends StatelessWidget {
  final String title;
  final double amount;
  final String currencySymbol;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;

  const _DashboardMetricCard({
    required this.title,
    required this.amount,
    required this.currencySymbol,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: bgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 16),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.hintColor,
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
              child: Text(
                AppFormatters.currency(amount, symbol: currencySymbol),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'This month',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.hintColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
