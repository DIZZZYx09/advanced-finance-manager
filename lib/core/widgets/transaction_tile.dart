import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_helper.dart';
import '../../features/transactions/data/transaction_model.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final String currencySymbol;
  final VoidCallback? onTap;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.currencySymbol = '₦',
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoryColor = IconHelper.colorFromHex(transaction.categoryColorHex);
    final amountColor = transaction.isIncome ? AppColors.incomeGreen : AppColors.expenseRed;
    final prefix = transaction.isIncome ? '+' : '-';
    final parsedDate = DateTime.tryParse(transaction.date);

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CircleAvatar(
        backgroundColor: categoryColor.withValues(alpha: 0.14),
        child: Icon(
          IconHelper.fromKey(transaction.categoryIconKey),
          color: categoryColor,
          size: 20,
        ),
      ),
      title: Text(
        transaction.description,
        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${transaction.categoryName ?? 'General'} • ${parsedDate != null ? AppFormatters.shortDate(parsedDate) : transaction.date}',
        style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
      ),
      trailing: Text(
        '$prefix${AppFormatters.currency(transaction.amount, symbol: currencySymbol)}',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: amountColor,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}