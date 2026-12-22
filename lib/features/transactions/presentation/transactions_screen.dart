import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirm_action_dialog.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/error_state_view.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../settings/providers/settings_providers.dart';
import '../data/transaction_model.dart';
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

  String _formatGroupHeader(String isoDate) {
    final now = DateTime.now();
    final todayIso = AppFormatters.isoDate(now);
    final yesterdayIso = AppFormatters.isoDate(
      now.subtract(const Duration(days: 1)),
    );
    if (isoDate == todayIso) return 'Today';
    if (isoDate == yesterdayIso) return 'Yesterday';
    return AppFormatters.shortDate(DateTime.parse(isoDate));
  }

  void _clearAllFilters() {
    _searchController.clear();
    ref.read(transactionSearchProvider.notifier).state = '';
    ref.read(transactionTypeFilterProvider.notifier).state = null;
    ref.read(transactionCategoryFilterProvider.notifier).state = null;
    ref.read(transactionDateRangeProvider.notifier).state = null;
    ref.read(transactionSortProvider.notifier).state = 'newest';
    setState(() {});
  }

  Future<void> _showDateRangeDialog() async {
    final current = ref.read(transactionDateRangeProvider);
    DateTime? from = current?.start;
    DateTime? to = current?.end;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final theme = Theme.of(ctx);
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              'Date range',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: from ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setDialogState(() => from = picked);
                    }
                  },
                  icon: const Icon(Icons.calendar_today_outlined, size: 17),
                  label: Text(
                    from != null
                        ? 'From: ${AppFormatters.shortDate(from!)}'
                        : 'Select start date',
                  ),
                  style: OutlinedButton.styleFrom(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: to ?? from ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setDialogState(() => to = picked);
                    }
                  },
                  icon: const Icon(Icons.calendar_today_outlined, size: 17),
                  label: Text(
                    to != null
                        ? 'To: ${AppFormatters.shortDate(to!)}'
                        : 'Select end date',
                  ),
                  style: OutlinedButton.styleFrom(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
                if (from != null && to != null && from!.isAfter(to!)) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Start date must come before end date.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.expenseRed,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  ref.read(transactionDateRangeProvider.notifier).state = null;
                  Navigator.pop(ctx);
                },
                child: const Text('Clear dates'),
              ),
              FilledButton(
                onPressed: (from != null && to != null && !from!.isAfter(to!))
                    ? () {
                        ref.read(transactionDateRangeProvider.notifier).state =
                            DateTimeRange(start: from!, end: to!);
                        Navigator.pop(ctx);
                      }
                    : null,
                child: const Text('Apply dates'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showFilterSortDialog() async {
    final activeType = ref.read(transactionTypeFilterProvider);
    int? selectedCategory = ref.read(transactionCategoryFilterProvider);
    String selectedSort = ref.read(transactionSortProvider);
    final categories = await ref.read(categoriesProvider(activeType).future);

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Filter & sort',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<int?>(
                initialValue: selectedCategory,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('All categories'),
                  ),
                  ...categories.map(
                    (c) => DropdownMenuItem<int?>(
                      value: c.id,
                      child: Text(c.name),
                    ),
                  ),
                ],
                onChanged: (val) =>
                    setDialogState(() => selectedCategory = val),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: selectedSort,
                decoration: const InputDecoration(labelText: 'Sort by'),
                items: const [
                  DropdownMenuItem(value: 'newest', child: Text('Newest')),
                  DropdownMenuItem(value: 'oldest', child: Text('Oldest')),
                  DropdownMenuItem(
                    value: 'highest',
                    child: Text('Highest amount'),
                  ),
                ],
                onChanged: (val) =>
                    setDialogState(() => selectedSort = val ?? 'newest'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                ref.read(transactionCategoryFilterProvider.notifier).state =
                    null;
                ref.read(transactionSortProvider.notifier).state = 'newest';
                Navigator.pop(ctx);
              },
              child: const Text('Reset filters'),
            ),
            FilledButton(
              onPressed: () {
                ref.read(transactionCategoryFilterProvider.notifier).state =
                    selectedCategory;
                ref.read(transactionSortProvider.notifier).state = selectedSort;
                Navigator.pop(ctx);
              },
              child: const Text('Apply filters'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final txnsAsync = ref.watch(transactionsProvider);
    final activeType = ref.watch(transactionTypeFilterProvider);
    final activeCategoryId = ref.watch(transactionCategoryFilterProvider);
    final activeDateRange = ref.watch(transactionDateRangeProvider);
    final activeSort = ref.watch(transactionSortProvider);
    final currencySymbol =
        ref.watch(settingsProvider).value?.currencySymbol ?? '₦';

    final filterCount =
        (activeCategoryId != null ? 1 : 0) +
        (activeSort != 'newest' ? 1 : 0) +
        (activeDateRange != null ? 1 : 0);
    final hasAnyFilter =
        activeType != null ||
        filterCount > 0 ||
        _searchController.text.isNotEmpty;

    final tealInk = isDark ? AppColors.darkTealInk : AppColors.lightTealInk;
    final tealWash = isDark ? AppColors.darkTealWash : AppColors.lightTealWash;
    final badInk = isDark ? AppColors.darkBad : AppColors.lightBad;
    final badWash = isDark ? AppColors.darkBadWash : AppColors.lightBadWash;
    final goodInk = isDark ? AppColors.darkGood : AppColors.lightGood;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Transactions',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.4),
        ),
        actions: [
          IconButton(
            tooltip: 'Date range',
            icon: Icon(
              Icons.calendar_today_outlined,
              size: 20,
              color: activeDateRange != null ? tealInk : null,
            ),
            onPressed: _showDateRangeDialog,
          ),
          IconButton(
            tooltip: 'Filter and sort',
            icon: Icon(
              Icons.tune,
              color: (activeCategoryId != null || activeSort != 'newest')
                  ? tealInk
                  : null,
            ),
            onPressed: _showFilterSortDialog,
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTransactionFormSheet(context),
        backgroundColor: AppColors.tealAccent,
        foregroundColor: const Color(0xFF041B1A),
        icon: const Icon(Icons.add),
        label: const Text('Add', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search transactions',
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(transactionSearchProvider.notifier).state =
                              '';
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
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Row(
              children: [
                for (final item in [
                  ('All', null),
                  ('Income', 'income'),
                  ('Expense', 'expense'),
                ]) ...[
                  ChoiceChip(
                    label: Text(item.$1),
                    selected: activeType == item.$2,
                    selectedColor: tealWash,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: activeType == item.$2 ? tealInk : theme.hintColor,
                    ),
                    side: BorderSide(
                      color: activeType == item.$2
                          ? Colors.transparent
                          : theme.dividerColor,
                    ),
                    shape: const StadiumBorder(),
                    showCheckmark: false,
                    onSelected: (_) {
                      ref.read(transactionTypeFilterProvider.notifier).state =
                          item.$2;
                      ref
                              .read(transactionCategoryFilterProvider.notifier)
                              .state =
                          null;
                    },
                  ),
                  const SizedBox(width: 8),
                ],
                ActionChip(
                  avatar: const Icon(Icons.tune, size: 16),
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Filters',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (filterCount > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: tealWash,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$filterCount',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: tealInk,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  shape: const StadiumBorder(),
                  side: BorderSide(color: theme.dividerColor),
                  onPressed: _showFilterSortDialog,
                ),
              ],
            ),
          ),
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
                    message: hasAnyFilter
                        ? 'No transactions match these filters.'
                        : 'Add your first income or expense to start tracking.',
                    actionLabel: hasAnyFilter
                        ? 'Reset filters'
                        : 'Add Transaction',
                    onAction: hasAnyFilter
                        ? _clearAllFilters
                        : () => showTransactionFormSheet(context),
                  );
                }

                final Map<String, List<TransactionModel>> grouped = {};
                for (final transaction in txns) {
                  grouped
                      .putIfAbsent(transaction.date, () => [])
                      .add(transaction);
                }

                final dates = grouped.keys.toList()
                  ..sort(
                    (a, b) => activeSort == 'oldest'
                        ? a.compareTo(b)
                        : b.compareTo(a),
                  );

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  itemCount: dates.length,
                  itemBuilder: (context, groupIndex) {
                    final dateIso = dates[groupIndex];
                    final dayItems = [...grouped[dateIso]!];
                    if (activeSort == 'highest') {
                      dayItems.sort((a, b) => b.amount.compareTo(a.amount));
                    }

                    final dayNet = dayItems.fold(
                      0.0,
                      (sum, transaction) =>
                          sum +
                          (transaction.isIncome
                              ? transaction.amount
                              : -transaction.amount),
                    );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(2, 12, 2, 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatGroupHeader(dateIso),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${dayNet < 0 ? '−' : '+'}${AppFormatters.currency(dayNet.abs(), symbol: currencySymbol)}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: dayNet < 0 ? badInk : goodInk,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              for (int i = 0; i < dayItems.length; i++) ...[
                                _buildRow(
                                  dayItems[i],
                                  currencySymbol,
                                  tealWash,
                                  tealInk,
                                  badWash,
                                  badInk,
                                  theme,
                                ),
                                if (i < dayItems.length - 1)
                                  const Divider(height: 1),
                              ],
                            ],
                          ),
                        ),
                      ],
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

  Widget _buildRow(
    TransactionModel transaction,
    String currencySymbol,
    Color tealWash,
    Color tealInk,
    Color badWash,
    Color badInk,
    ThemeData theme,
  ) {
    final isExpanded = _expandedTransactionId == transaction.id;
    return Column(
      children: [
        TransactionTile(
          transaction: transaction,
          currencySymbol: currencySymbol,
          onTap: () => setState(
            () => _expandedTransactionId = isExpanded ? null : transaction.id,
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: isExpanded
              ? Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Date',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.hintColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  AppFormatters.shortDate(
                                    DateTime.parse(transaction.date),
                                  ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Exact Amount',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.hintColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${transaction.isIncome ? '+' : '−'}${AppFormatters.currency(transaction.amount, symbol: currencySymbol)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          FilledButton.tonal(
                            onPressed: () => showTransactionFormSheet(
                              context,
                              existingTransaction: transaction,
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: tealWash,
                              foregroundColor: tealInk,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Edit',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.tonal(
                            onPressed: () async {
                              final confirmed = await showConfirmActionDialog(
                                context,
                                title: 'Delete transaction?',
                                message:
                                    'Remove "${transaction.description}" permanently?',
                              );
                              if (confirmed && transaction.id != null) {
                                await ref
                                    .read(transactionsProvider.notifier)
                                    .deleteTransaction(transaction.id!);
                              }
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: badWash,
                              foregroundColor: badInk,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Delete',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
