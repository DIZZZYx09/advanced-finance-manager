import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_constants.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/widgets/confirm_action_dialog.dart';
import '../../budgets/providers/budget_providers.dart';
import '../../savings/providers/savings_providers.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../providers/settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading settings: $e')),
        data: (settings) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Preferences', style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.secondary)),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.currency_exchange),
                    title: const Text('Currency'),
                    subtitle: Text('${settings.currencyCode} (${settings.currencySymbol})'),
                    trailing: DropdownButton<String>(
                      value: settings.currencyCode,
                      underline: const SizedBox.shrink(),
                      items: AppConstants.supportedCurrencies
                          .map((c) => DropdownMenuItem<String>(
                                value: c['code'],
                                child: Text('${c['code']} (${c['symbol']})'),
                              ))
                          .toList(),
                      onChanged: (code) {
                        if (code == null) return;
                        final match = AppConstants.supportedCurrencies.firstWhere((c) => c['code'] == code);
                        ref.read(settingsProvider.notifier).updateCurrency(match['code']!, match['symbol']!);
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.brightness_6_outlined),
                    title: const Text('Theme'),
                    trailing: DropdownButton<ThemeMode>(
                      value: settings.themeMode,
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                        DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                        DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
                      ],
                      onChanged: (mode) {
                        if (mode != null) {
                          ref.read(settingsProvider.notifier).updateThemeMode(mode);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Data Management', style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.error)),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: Icon(Icons.delete_forever_outlined, color: theme.colorScheme.error),
                title: Text('Clear All Financial Data', style: TextStyle(color: theme.colorScheme.error)),
                subtitle: const Text('Removes all transactions, budgets, and savings goals'),
                onTap: () async {
                  final confirmed = await showConfirmActionDialog(
                    context,
                    title: 'Reset All Data?',
                    message: 'This permanently deletes all recorded transactions, budgets, and savings goals. Default categories will remain.',
                    confirmLabel: 'Clear Data',
                  );
                  if (!confirmed) return;

                  await DatabaseHelper.instance.clearAllUserData();
                  ref.invalidate(transactionsProvider);
                  ref.invalidate(budgetsProvider);
                  ref.invalidate(savingsGoalsProvider);

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('All financial data cleared')),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}