import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();

  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tetsaver.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // Force delete old database to ensure clean schema
    await deleteDatabase(path);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      // Drop all existing tables to ensure a clean schema reset
      await db.execute('DROP TABLE IF EXISTS receipts');
      await db.execute('DROP TABLE IF EXISTS purchases');
      await db.execute('DROP TABLE IF EXISTS price_checks');
      await db.execute('DROP TABLE IF EXISTS shopping_items');
      await db.execute('DROP TABLE IF EXISTS categories');
      await db.execute('DROP TABLE IF EXISTS sessions');
      await db.execute('DROP TABLE IF EXISTS users');
      await _createDB(db, newVersion);
    }
  }

  Future _createDB(Database db, int version) async {

    await db.execute('''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT UNIQUE NOT NULL,
      password TEXT NOT NULL
    )
    ''');

    await db.execute('''
    CREATE TABLE sessions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      userId INTEGER,
      FOREIGN KEY(userId) REFERENCES users(id)
    )
    ''');

    await db.execute('''
    CREATE TABLE custom_category_types (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER,
      name TEXT NOT NULL,
      icon TEXT NOT NULL,
      FOREIGN KEY(user_id) REFERENCES users(id)
    )
    ''');

    await db.execute('''
    CREATE TABLE categories (
      category_id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER,
      name TEXT,
      icon TEXT,
      budget REAL,
      created_at TEXT,
      FOREIGN KEY(user_id) REFERENCES users(id)
    )
    ''');

    await db.execute('''
    CREATE TABLE shopping_items (
      item_id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER,
      category_id INTEGER,
      item_name TEXT,
      target_price REAL,
      quantity INTEGER,
      note TEXT,
      status TEXT,
      created_at TEXT,
      FOREIGN KEY(user_id) REFERENCES users(id),
      FOREIGN KEY(category_id) REFERENCES categories(category_id)
    )
    ''');

    await db.execute('''
    CREATE TABLE price_checks (
      check_id INTEGER PRIMARY KEY AUTOINCREMENT,
      item_id INTEGER,
      checked_price REAL,
      check_date TEXT,
      store_name TEXT,
      FOREIGN KEY(item_id) REFERENCES shopping_items(item_id)
    )
    ''');

    await db.execute('''
    CREATE TABLE purchases (
      purchase_id INTEGER PRIMARY KEY AUTOINCREMENT,
      item_id INTEGER,
      actual_price REAL,
      quantity INTEGER,
      purchase_date TEXT,
      store_name TEXT,
      note TEXT,
      FOREIGN KEY(item_id) REFERENCES shopping_items(item_id)
    )
    ''');

    await db.execute('''
    CREATE TABLE receipts (
      receipt_id INTEGER PRIMARY KEY AUTOINCREMENT,
      purchase_id INTEGER,
      image_path TEXT,
      FOREIGN KEY(purchase_id) REFERENCES purchases(purchase_id)
    )
    ''');
  }

  /// Returns a map of category_id -> total spending (actual_price * quantity from purchases)
  Future<Map<int, double>> getSpendingByCategory() async {
    final db = await instance.database;
    final results = await db.rawQuery('''
      SELECT si.category_id, SUM(p.actual_price * p.quantity) as total_spent
      FROM purchases p
      INNER JOIN shopping_items si ON p.item_id = si.item_id
      GROUP BY si.category_id
    ''');
    final Map<int, double> spending = {};
    for (final row in results) {
      final categoryId = row['category_id'] as int?;
      final totalSpent = (row['total_spent'] as num?)?.toDouble() ?? 0;
      if (categoryId != null) {
        spending[categoryId] = totalSpent;
      }
    }
    return spending;
  }

  /// Returns spending per category for a given year/month and userId
  Future<Map<int, double>> getSpendingByCategoryForMonth(int userId, int year, int month) async {
    final db = await instance.database;
    final monthStr = month.toString().padLeft(2, '0');
    final prefix = '$year-$monthStr';
    final results = await db.rawQuery('''
      SELECT si.category_id, SUM(p.actual_price * p.quantity) as total_spent
      FROM purchases p
      INNER JOIN shopping_items si ON p.item_id = si.item_id
      WHERE si.user_id = ? AND p.purchase_date LIKE ?
      GROUP BY si.category_id
    ''', [userId, '$prefix%']);
    final Map<int, double> spending = {};
    for (final row in results) {
      final categoryId = row['category_id'] as int?;
      final totalSpent = (row['total_spent'] as num?)?.toDouble() ?? 0;
      if (categoryId != null) {
        spending[categoryId] = totalSpent;
      }
    }
    return spending;
  }

  /// Returns daily spending totals for a given year/month and userId
  Future<Map<String, double>> getDailySpendingForMonth(int userId, int year, int month) async {
    final db = await instance.database;
    final monthStr = month.toString().padLeft(2, '0');
    final prefix = '$year-$monthStr';
    final results = await db.rawQuery('''
      SELECT substr(p.purchase_date, 1, 10) as day, SUM(p.actual_price * p.quantity) as total_spent
      FROM purchases p
      INNER JOIN shopping_items si ON p.item_id = si.item_id
      WHERE si.user_id = ? AND p.purchase_date LIKE ?
      GROUP BY day
      ORDER BY day DESC
    ''', [userId, '$prefix%']);
    final Map<String, double> daily = {};
    for (final row in results) {
      final day = row['day'] as String?;
      final totalSpent = (row['total_spent'] as num?)?.toDouble() ?? 0;
      if (day != null) {
        daily[day] = totalSpent;
      }
    }
    return daily;
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}