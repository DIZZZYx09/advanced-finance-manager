import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirm_action_dialog.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/error_state_view.dart';
import '../../../core/widgets/status_badge.dart';
import '../../settings/providers/settings_providers.dart';
import '../providers/recurring_providers.dart';
import 'recurring_rule_form_sheet.dart';

class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final rulesAsync = ref.watch(recurringRulesProvider);
    final currencySymbol = ref.watch(settingsProvider).when(
      data: (settings) => settings.currencySymbol,
      loading: () => '₦',
      error: (_, _) => '₦',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recurring Rules'),
        actions: [
          IconButton(
            tooltip: 'Sync Due Transactions',
            icon: const Icon(Icons.sync),
            onPressed: () async {
              final count = await ref.read(recurringRulesProvider.notifier).runCatchUp();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(count == 0 ? 'All recurring transactions are up to date' : 'Generated $count due transaction(s)')),
                );
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showRecurringRuleFormSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Rule'),
      ),
      body: rulesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => ErrorStateView(
          message: err.toString(),
          onRetry: () => ref.invalidate(recurringRulesProvider),
        ),
        data: (rules) {
          if (rules.isEmpty) {
            return EmptyStateView(
              icon: Icons.repeat,
              title: 'No recurring rules yet',
              message: 'Automate repeated bills, subscriptions, or salaries with duplicate-safe scheduling.',
              actionLabel: 'Add Rule',
              onAction: () => showRecurringRuleFormSheet(context),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: rules.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final rule = rules[index];
              final amountColor = rule.isIncome ? AppColors.incomeGreen : AppColors.expenseRed;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(rule.description, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                          ),
                          StatusBadge(
                            label: rule.interval.toUpperCase(),
                            color: rule.isActive ? AppColors.tealAccent : Colors.grey,
                          ),
                          Switch(
                            value: rule.isActive,
                            onChanged: (val) {
                              if (rule.id != null) {
                                ref.read(recurringRulesProvider.notifier).toggleRule(rule.id!, val);
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${rule.categoryName ?? 'General'} • Next: ${rule.nextDueDate}',
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                          ),
                          Row(
                            children: [
                              Text(
                                '${rule.isIncome ? '+' : '-'}${AppFormatters.currency(rule.amount, symbol: currencySymbol)}',
                                style: theme.textTheme.bodyMedium?.copyWith(color: amountColor, fontWeight: FontWeight.w700),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 18),
                                onPressed: () async {
                                  final ok = await showConfirmActionDialog(
                                    context,
                                    title: 'Delete Recurring Rule',
                                    message: 'Stop future "${rule.description}" entries? Past transactions will remain.',
                                  );
                                  if (ok && rule.id != null) {
                                    ref.read(recurringRulesProvider.notifier).deleteRule(rule.id!);
                                  }
                                },
                              ),
                            ],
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
    );
  }
}