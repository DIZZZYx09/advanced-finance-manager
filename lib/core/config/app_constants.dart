class AppConstants {
  AppConstants._();

  static const String appName = 'Personal Finance Manager';
  static const String databaseName = 'personal_finance.db';
  static const int databaseVersion = 1;

  static const List<Map<String, String>> supportedCurrencies = [
    {'code': 'NGN', 'symbol': '₦', 'name': 'Nigerian Naira'},
    {'code': 'USD', 'symbol': '\$', 'name': 'US Dollar'},
    {'code': 'GBP', 'symbol': '£', 'name': 'British Pound'},
    {'code': 'EUR', 'symbol': '€', 'name': 'Euro'},
  ];

  static const String prefCurrencyCode = 'currency_code';
  static const String prefCurrencySymbol = 'currency_symbol';
  static const String prefThemeMode = 'theme_mode';
}