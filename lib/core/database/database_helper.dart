import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../config/app_constants.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Allows injecting an in-memory or FFI database during automated tests.
  static void setTestDatabase(Database db) {
    _database = db;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.databaseName);

    return openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onConfigure(Database db) async {
    // SQLite disables foreign key enforcement by default unless turned on here.
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await createTables(db);
    await seedDefaultCategories(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future schema migrations go here (e.g., if (oldVersion < 2) { ... }).
  }

  static Future<void> createTables(Database db) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        type TEXT NOT NULL CHECK(type IN ('income', 'expense')),
        icon_key TEXT NOT NULL,
        color_hex TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE recurring_rules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL CHECK(amount > 0),
        type TEXT NOT NULL CHECK(type IN ('income', 'expense')),
        category_id INTEGER NOT NULL,
        description TEXT NOT NULL,
        interval TEXT NOT NULL CHECK(interval IN ('daily', 'weekly', 'monthly', 'yearly')),
        start_date TEXT NOT NULL,
        next_due_date TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL CHECK(amount > 0),
        type TEXT NOT NULL CHECK(type IN ('income', 'expense')),
        category_id INTEGER NOT NULL,
        description TEXT NOT NULL,
        date TEXT NOT NULL,
        recurring_id INTEGER,
        created_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT,
        FOREIGN KEY (recurring_id) REFERENCES recurring_rules(id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_transactions_date ON transactions(date DESC)
    ''');

    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER,
        month_year TEXT NOT NULL,
        limit_amount REAL NOT NULL CHECK(limit_amount > 0),
        UNIQUE(category_id, month_year),
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE savings_goals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        target_amount REAL NOT NULL CHECK(target_amount > 0),
        current_amount REAL NOT NULL DEFAULT 0 CHECK(current_amount >= 0),
        target_date TEXT,
        is_completed INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE savings_contributions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        goal_id INTEGER NOT NULL,
        amount REAL NOT NULL CHECK(amount > 0),
        date TEXT NOT NULL,
        note TEXT,
        FOREIGN KEY (goal_id) REFERENCES savings_goals(id) ON DELETE CASCADE
      )
    ''');
  }

  static Future<void> seedDefaultCategories(Database db) async {
    final defaults = [
      {'name': 'Salary', 'type': 'income', 'icon_key': 'work', 'color_hex': '#16A34A'},
      {'name': 'Freelance', 'type': 'income', 'icon_key': 'laptop', 'color_hex': '#0D9488'},
      {'name': 'Investments', 'type': 'income', 'icon_key': 'trending_up', 'color_hex': '#2563EB'},
      {'name': 'Other Income', 'type': 'income', 'icon_key': 'attach_money', 'color_hex': '#65A30D'},
      {'name': 'Food & Dining', 'type': 'expense', 'icon_key': 'restaurant', 'color_hex': '#EA580C'},
      {'name': 'Transport', 'type': 'expense', 'icon_key': 'directions_car', 'color_hex': '#0284C7'},
      {'name': 'Housing & Bills', 'type': 'expense', 'icon_key': 'home', 'color_hex': '#7C3AED'},
      {'name': 'Shopping', 'type': 'expense', 'icon_key': 'shopping_bag', 'color_hex': '#DB2777'},
      {'name': 'Health', 'type': 'expense', 'icon_key': 'local_hospital', 'color_hex': '#DC2626'},
      {'name': 'Education', 'type': 'expense', 'icon_key': 'school', 'color_hex': '#4F46E5'},
      {'name': 'Entertainment', 'type': 'expense', 'icon_key': 'movie', 'color_hex': '#D97706'},
      {'name': 'Other Expense', 'type': 'expense', 'icon_key': 'category', 'color_hex': '#64748B'},
    ];

    final batch = db.batch();
    for (final category in defaults) {
      batch.insert('categories', category, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    await batch.commit(noResult: true);
  }

  Future<void> clearAllUserData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('savings_contributions');
      await txn.delete('savings_goals');
      await txn.delete('budgets');
      await txn.delete('transactions');
      await txn.delete('recurring_rules');
    });
  }
}