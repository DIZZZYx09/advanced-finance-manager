import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/csv_exporter.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/icon_helper.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/error_state_view.dart';
import '../../../core/widgets/summary_metric_card.dart';
import '../../settings/providers/settings_providers.dart';
import '../../transactions/providers/transaction_providers.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  int _touchedPieIndex = -1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final txnsAsync = ref.watch(transactionsProvider);
    final currencySymbol = ref.watch(settingsProvider).maybeWhen(
          data: (settings) => settings.currencySymbol,
          orElse: () => '₦',
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          TextButton.icon(
            onPressed: () async {
              final txns = txnsAsync.maybeWhen(
                data: (transactions) => transactions,
                orElse: () => <Never>[],
              );
              if (txns.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No transactions to export')),
                );
                return;
              }
              await CsvExporter.exportAndShareTransactions(txns);
            },
            icon: const Icon(Icons.download_outlined, size: 18),
            label: const Text('CSV'),
          ),
        ],
      ),
      body: txnsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateView(
          message: e.toString(),
          onRetry: () => ref.invalidate(transactionsProvider),
        ),
        data: (txns) {
          if (txns.isEmpty) {
            return const EmptyStateView(
              icon: Icons.bar_chart_outlined,
              title: 'No report data yet',
              message: 'Add a few transactions to see your income vs. expense and category charts.',
            );
          }

          double totalIncome = 0;
          double totalExpense = 0;
          final Map<String, double> categoryTotals = {};
          final Map<String, Color> categoryColors = {};

          for (final t in txns) {
            if (t.isIncome) {
              totalIncome += t.amount;
            } else {
              totalExpense += t.amount;
              final name = t.categoryName ?? 'Other';
              categoryTotals[name] = (categoryTotals[name] ?? 0) + t.amount;
              categoryColors[name] = IconHelper.colorFromHex(t.categoryColorHex);
            }
          }

          final netFlow = totalIncome - totalExpense;
          final savingsRate = totalIncome > 0 ? ((netFlow / totalIncome) * 100).clamp(-999.0, 100.0) : 0.0;
          final maxBar = (totalIncome > totalExpense ? totalIncome : totalExpense) * 1.25;
          final categoryEntries = categoryTotals.entries.toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Row(
                children: [
                  Expanded(
                    child: SummaryMetricCard(
                      label: 'Net Cash Flow',
                      value: AppFormatters.currency(netFlow, symbol: currencySymbol),
                      icon: netFlow >= 0 ? Icons.trending_up : Icons.trending_down,
                      iconColor: netFlow >= 0 ? AppColors.incomeGreen : AppColors.expenseRed,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SummaryMetricCard(
                      label: 'Savings Rate',
                      value: '${savingsRate.toStringAsFixed(1)}%',
                      icon: Icons.savings_outlined,
                      iconColor: AppColors.tealAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Income vs Expenses', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('Tap a bar to view exact amount', style: theme.textTheme.labelSmall?.copyWith(color: theme.hintColor)),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 210,
                        child: BarChart(
                          BarChartData(
                            maxY: maxBar <= 0 ? 100 : maxBar,
                            borderData: FlBorderData(show: false),
                            gridData: const FlGridData(show: true, drawVerticalLine: false),
                            barTouchData: BarTouchData(
                              touchTooltipData: BarTouchTooltipData(
                                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                  final label = group.x == 0 ? 'Income' : 'Expenses';
                                  return BarTooltipItem(
                                    '$label\n${AppFormatters.currency(rod.toY, symbol: currencySymbol)}',
                                    const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                                  );
                                },
                              ),
                            ),
                            titlesData: FlTitlesData(
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, _) => Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(value == 0 ? 'Income' : 'Expenses'),
                                  ),
                                ),
                              ),
                            ),
                            barGroups: [
                              BarChartGroupData(
                                x: 0,
                                barRods: [
                                  BarChartRodData(toY: totalIncome, color: AppColors.incomeGreen, width: 34, borderRadius: BorderRadius.circular(8)),
                                ],
                              ),
                              BarChartGroupData(
                                x: 1,
                                barRods: [
                                  BarChartRodData(toY: totalExpense, color: AppColors.expenseRed, width: 34, borderRadius: BorderRadius.circular(8)),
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
              if (categoryEntries.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Spending by Category', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text('Tap a slice to inspect', style: theme.textTheme.labelSmall?.copyWith(color: theme.hintColor)),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 200,
                          child: PieChart(
                            PieChartData(
                              pieTouchData: PieTouchData(
                                touchCallback: (event, response) {
                                  if (!event.isInterestedForInteractions || response == null || response.touchedSection == null) {
                                    setState(() => _touchedPieIndex = -1);
                                    return;
                                  }
                                  setState(() => _touchedPieIndex = response.touchedSection!.touchedSectionIndex);
                                },
                              ),
                              sectionsSpace: 2,
                              centerSpaceRadius: 42,
                              sections: List.generate(categoryEntries.length, (i) {
                                final entry = categoryEntries[i];
                                final isTouched = i == _touchedPieIndex;
                                final pct = totalExpense <= 0 ? 0 : (entry.value / totalExpense * 100);
                                return PieChartSectionData(
                                  color: categoryColors[entry.key] ?? AppColors.tealAccent,
                                  value: entry.value,
                                  title: '${pct.toStringAsFixed(0)}%',
                                  radius: isTouched ? 62 : 52,
                                  titleStyle: TextStyle(
                                    fontSize: isTouched ? 14 : 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                );
                              }),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...categoryEntries.map(
                          (entry) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: categoryColors[entry.key] ?? AppColors.tealAccent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(child: Text(entry.key)),
                                Text(
                                  AppFormatters.currency(entry.value, symbol: currencySymbol),
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}