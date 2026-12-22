import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/csv_exporter.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/icon_helper.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/error_state_view.dart';
import '../../settings/providers/settings_providers.dart';
import '../../transactions/providers/transaction_providers.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String _timeframe = 'This Month';
  int _touchedPieIndex = -1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final txnsAsync = ref.watch(transactionsProvider);
    final currencySymbol =
        ref.watch(settingsProvider).value?.currencySymbol ?? '₦';
    final tealInk = isDark ? AppColors.darkTealInk : AppColors.lightTealInk;
    final tealWash = isDark ? AppColors.darkTealWash : AppColors.lightTealWash;
    final goodInk = isDark ? AppColors.darkGood : AppColors.lightGood;
    final badInk = isDark ? AppColors.darkBad : AppColors.lightBad;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Reports',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.4),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.tonalIcon(
              onPressed: () async {
                final txns = ref.read(transactionsProvider).value ?? [];
                if (txns.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('No transactions to export')),
                  );
                  return;
                }
                await CsvExporter.exportAndShareTransactions(txns);
              },
              style: FilledButton.styleFrom(
                backgroundColor: tealWash,
                foregroundColor: tealInk,
              ),
              icon: const Icon(Icons.download_outlined, size: 17),
              label: const Text('Export CSV'),
            ),
          ),
        ],
      ),
      body: txnsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorStateView(
          message: error.toString(),
          onRetry: () => ref.invalidate(transactionsProvider),
        ),
        data: (transactions) {
          final now = DateTime.now();
          final monthPrefix = AppFormatters.isoDate(now).substring(0, 7);
          final yearPrefix = '${now.year}';

          final filtered = transactions.where((transaction) {
            if (_timeframe == 'This Month') {
              return transaction.date.startsWith(monthPrefix);
            }
            if (_timeframe == 'This Year') {
              return transaction.date.startsWith(yearPrefix);
            }
            return true;
          }).toList();

          final income = filtered
              .where((transaction) => transaction.isIncome)
              .fold<double>(0, (sum, transaction) => sum + transaction.amount);
          final expense = filtered
              .where((transaction) => !transaction.isIncome)
              .fold<double>(0, (sum, transaction) => sum + transaction.amount);
          final net = income - expense;
          final savingsRate = income > 0 ? ((net / income) * 100).round() : 0;

          final categoryTotals = <String, double>{};
          final categoryColors = <String, String?>{};
          for (final transaction in filtered.where(
            (transaction) => !transaction.isIncome,
          )) {
            final name = transaction.categoryName ?? 'Other';
            categoryTotals[name] =
                (categoryTotals[name] ?? 0) + transaction.amount;
            categoryColors[name] = transaction.categoryColorHex;
          }
          final categories = categoryTotals.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'This Month', label: Text('This Month')),
                  ButtonSegment(value: 'This Year', label: Text('This Year')),
                  ButtonSegment(value: 'All Time', label: Text('All Time')),
                ],
                selected: {_timeframe},
                showSelectedIcon: false,
                onSelectionChanged: (selection) {
                  setState(() {
                    _timeframe = selection.first;
                    _touchedPieIndex = -1;
                  });
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Net Cash Flow',
                      value:
                          '${net < 0 ? '−' : '+'}${AppFormatters.currency(net.abs(), symbol: currencySymbol)}',
                      icon: Icons.swap_horiz,
                      color: net < 0 ? badInk : tealInk,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Savings Rate',
                      value: '$savingsRate%',
                      icon: Icons.savings_outlined,
                      color: goodInk,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                const EmptyStateView(
                  icon: Icons.bar_chart_outlined,
                  title: 'No data for this period',
                  message: 'Switch the timeframe or add transactions.',
                )
              else ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Income vs Expenses',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 200,
                          child: BarChart(
                            BarChartData(
                              alignment: BarChartAlignment.spaceAround,
                              gridData: FlGridData(
                                drawVerticalLine: false,
                                getDrawingHorizontalLine: (_) => FlLine(
                                  color: theme.dividerColor,
                                  dashArray: const [4, 4],
                                ),
                              ),
                              borderData: FlBorderData(show: false),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) => Text(
                                      value == 0 ? 'Income' : 'Expenses',
                                    ),
                                  ),
                                ),
                              ),
                              barGroups: [
                                BarChartGroupData(
                                  x: 0,
                                  barRods: [
                                    BarChartRodData(
                                      toY: income,
                                      color: AppColors.incomeGreen,
                                      width: 56,
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(12),
                                      ),
                                    ),
                                  ],
                                ),
                                BarChartGroupData(
                                  x: 1,
                                  barRods: [
                                    BarChartRodData(
                                      toY: expense,
                                      color: AppColors.expenseRed,
                                      width: 56,
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(12),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (categories.isNotEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Spending by Category',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 180,
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 3,
                                centerSpaceRadius: 56,
                                pieTouchData: PieTouchData(
                                  touchCallback: (event, response) {
                                    if (!event.isInterestedForInteractions ||
                                        response?.touchedSection == null) {
                                      setState(() => _touchedPieIndex = -1);
                                      return;
                                    }
                                    setState(
                                      () => _touchedPieIndex = response!
                                          .touchedSection!
                                          .touchedSectionIndex,
                                    );
                                  },
                                ),
                                sections: [
                                  for (int i = 0; i < categories.length; i++)
                                    PieChartSectionData(
                                      value: categories[i].value,
                                      color: IconHelper.colorFromHex(
                                        categoryColors[categories[i].key],
                                      ),
                                      radius: i == _touchedPieIndex ? 28 : 20,
                                      showTitle: false,
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          for (final category in categories)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  Expanded(child: Text(category.key)),
                                  Text(
                                    AppFormatters.currency(
                                      category.value,
                                      symbol: currencySymbol,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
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
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.hintColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
