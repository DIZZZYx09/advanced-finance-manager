import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static String currency(double amount, {String symbol = '₦'}) {
    final formatter = NumberFormat.currency(symbol: symbol, decimalDigits: 2);
    return formatter.format(amount);
  }

  static String shortDate(DateTime date) {
    return DateFormat('MMM d, y').format(date);
  }

  static String isoDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String monthYearKey(DateTime date) {
    return DateFormat('yyyy-MM').format(date);
  }

  static String monthYearLabel(DateTime date) {
    return DateFormat('MMMM y').format(date);
  }
}