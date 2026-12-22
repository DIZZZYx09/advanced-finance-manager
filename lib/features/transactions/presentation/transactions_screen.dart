import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirm_action_dialog.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/error_state_view.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../settings/providers/settings_providers.dart';
import '../providers/transaction_providers.dart';
import 'transaction_form_sheet.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _searchController = TextEditingController();
  int? _expandedTransactionId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final txnsAsync = ref.watch(transactionsProvider);
    final activeFilter = ref.watch(transactionTypeFilterProvider);
    final settingsAsync = ref.watch(settingsProvider);
    final currencySymbol = settingsAsync.when(
      data: (settings) => settings.currencySymbol,
      loading: () => '₦',
      error: (_, _) => '₦',
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTransactionFormSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search description or category...',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(transactionSearchProvider.notifier).state = '';
                          setState(() {});
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                ref.read(transactionSearchProvider.notifier).state = value;
                setState(() {});
              },
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: activeFilter == null,
                  onSelected: (_) => ref.read(transactionTypeFilterProvider.notifier).state = null,
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Income'),
                  selected: activeFilter == 'income',
                  onSelected: (_) => ref.read(transactionTypeFilterProvider.notifier).state = 'income',
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Expense'),
                  selected: activeFilter == 'expense',
                  onSelected: (_) => ref.read(transactionTypeFilterProvider.notifier).state = 'expense',
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: txnsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => ErrorStateView(
                message: err.toString(),
                onRetry: () => ref.invalidate(transactionsProvider),
              ),
              data: (txns) {
                if (txns.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.receipt_long_outlined,
                    title: 'No transactions found',
                    message: 'Add a new transaction or clear your search filter.',
                    actionLabel: 'Add Transaction',
                    onAction: () => showTransactionFormSheet(context),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: txns.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final txn = txns[index];
                    final isExpanded = _expandedTransactionId == txn.id;

                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          TransactionTile(
                            transaction: txn,
                            currencySymbol: currencySymbol,
                            onTap: () => setState(() {
                              _expandedTransactionId = isExpanded ? null : txn.id;
                            }),
                          ),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            child: isExpanded
                                ? Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                                    color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Date: ${txn.date} • Amount: ${AppFormatters.currency(txn.amount, symbol: currencySymbol)}',
                                          style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            TextButton.icon(
                                              onPressed: () => showTransactionFormSheet(context, existingTransaction: txn),
                                              icon: const Icon(Icons.edit_outlined, size: 18),
                                              label: const Text('Edit'),
                                            ),
                                            const SizedBox(width: 8),
                                            TextButton.icon(
                                              style: TextButton.styleFrom(foregroundColor: AppColors.expenseRed),
                                              onPressed: () async {
                                                final ok = await showConfirmActionDialog(
                                                  context,
                                                  title: 'Delete Transaction',
                                                  message: 'Remove "${txn.description}" permanently?',
                                                );
                                                if (ok && txn.id != null) {
                                                  await ref.read(transactionsProvider.notifier).deleteTransaction(txn.id!);
                                                }
                                              },
                                              icon: const Icon(Icons.delete_outline, size: 18),
                                              label: const Text('Delete'),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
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