import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../features/transactions/data/transaction_model.dart';

class CsvExporter {
  CsvExporter._();

  static String buildTransactionsCsv(List<TransactionModel> transactions) {
    final rows = <List<dynamic>>[
      ['ID', 'Date', 'Type', 'Category', 'Description', 'Amount'],
      ...transactions.map(
        (t) => [
          t.id ?? '',
          t.date,
          t.type,
          t.categoryName ?? '',
          t.description,
          t.amount.toStringAsFixed(2),
        ],
      ),
    ];
    return csv.encode(rows);
  }

  static Future<void> exportAndShareTransactions(List<TransactionModel> transactions) async {
    final csvData = buildTransactionsCsv(transactions);
    final dir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final file = File('${dir.path}/finance_report_$timestamp.csv');
    await file.writeAsString(csvData);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        subject: 'Personal Finance Report',
        text: 'Exported transactions from Personal Finance Manager.',
      ),
    );
  }
}