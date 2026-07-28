import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

class AppDatabase {
  AppDatabase();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'hupier.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
    CREATE TABLE accounts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      type TEXT NOT NULL CHECK (type IN ('cash', 'bank', 'ewallet')),
      initial_balance REAL NOT NULL DEFAULT 0,
      current_balance REAL NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL
    )
  ''');

    await db.execute('''
    CREATE TABLE categories (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
      icon TEXT,
      color TEXT
    )
  ''');

    await db.execute('''
    CREATE TABLE transactions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      account_id INTEGER NOT NULL,
      category_id INTEGER NOT NULL,
      amount REAL NOT NULL,
      type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
      date TEXT NOT NULL,
      time TEXT,
      note TEXT,
      created_at TEXT NOT NULL,
      FOREIGN KEY (account_id) REFERENCES accounts (id) ON DELETE RESTRICT,
      FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE RESTRICT
    )
  ''');

    await db.execute('''
    CREATE TABLE budgets (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      category_id INTEGER NOT NULL,
      month TEXT NOT NULL,
      limit_amount REAL NOT NULL,
      FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE,
      UNIQUE (category_id, month)
    )
  ''');
    await seedDefaultData(db);
  }

  /// Seed dữ liệu mặc định khi tạo database lần đầu.
  /// Gọi hàm này bên trong onCreate của databaseProvider.
  Future<void> seedDefaultData(Database db) async {
    final now = DateTime.now();

    // --- 1. Categories + Accounts trước, vì transactions/budgets cần FK tới chúng ---
    final categoryBatch = db.batch();

    final defaultCategories = [
      {
        'name': 'Ăn uống',
        'type': 'expense',
        'icon': 'restaurant',
        'color': '#D85A30',
      },
      {
        'name': 'Di chuyển',
        'type': 'expense',
        'icon': 'directions_car',
        'color': '#EF9F27',
      },
      {
        'name': 'Mua sắm',
        'type': 'expense',
        'icon': 'shopping_bag',
        'color': '#7F77DD',
      },
      {
        'name': 'Hóa đơn',
        'type': 'expense',
        'icon': 'receipt',
        'color': '#E24B4A',
      },
      {
        'name': 'Giải trí',
        'type': 'expense',
        'icon': 'movie',
        'color': '#5B9BD5',
      },
      {
        'name': 'Sức khỏe',
        'type': 'expense',
        'icon': 'local_hospital',
        'color': '#EC6BA0',
      },
      {'name': 'Lương', 'type': 'income', 'icon': 'work', 'color': '#639922'},
      {
        'name': 'Thưởng',
        'type': 'income',
        'icon': 'card_giftcard',
        'color': '#5DCAA5',
      },
    ];
    for (final category in defaultCategories) {
      categoryBatch.insert('categories', category);
    }

    final defaultAccounts = [
      {
        'name': 'Tiền mặt',
        'type': 'cash',
        'initial_balance': 500000.0,
        'current_balance': 500000.0,
        'created_at': now.toIso8601String(),
      },
      {
        'name': 'Vietcombank',
        'type': 'bank',
        'initial_balance': 5000000.0,
        'current_balance': 5000000.0,
        'created_at': now.toIso8601String(),
      },
      {
        'name': 'Momo',
        'type': 'ewallet',
        'initial_balance': 200000.0,
        'current_balance': 200000.0,
        'created_at': now.toIso8601String(),
      },
    ];
    for (final account in defaultAccounts) {
      categoryBatch.insert('accounts', account);
    }

    await categoryBatch.commit(noResult: true);

    // --- 2. Query lại id thật theo tên, KHÔNG giả định thứ tự autoincrement ---
    // (an toàn hơn nhiều nếu sau này đổi thứ tự insert ở trên)
    final categoryRows = await db.query('categories');
    final categoryIdByName = {
      for (final row in categoryRows) row['name'] as String: row['id'] as int,
    };

    final accountRows = await db.query('accounts');
    final accountIdByName = {
      for (final row in accountRows) row['name'] as String: row['id'] as int,
    };

    // --- 3. Budgets cho tháng hiện tại ---
    final currentMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    final budgetBatch = db.batch();
    budgetBatch.insert('budgets', {
      'category_id': categoryIdByName['Ăn uống'],
      'month': currentMonth,
      'limit_amount': 3000000.0,
    });
    budgetBatch.insert('budgets', {
      'category_id': categoryIdByName['Di chuyển'],
      'month': currentMonth,
      'limit_amount': 1500000.0,
    });
    budgetBatch.insert('budgets', {
      'category_id': categoryIdByName['Mua sắm'],
      'month': currentMonth,
      'limit_amount': 2000000.0,
    });

    // --- 4. Vài transaction mẫu để danh sách/dashboard không trống khi demo ---
    final sampleTransactions = [
      {
        'account': 'Vietcombank',
        'category': 'Lương',
        'amount': 15000000.0,
        'type': 'income',
        'daysAgo': 2,
        'note': 'Lương tháng',
      },
      {
        'account': 'Tiền mặt',
        'category': 'Ăn uống',
        'amount': 85000.0,
        'type': 'expense',
        'daysAgo': 0,
        'note': 'Ăn trưa',
      },
      {
        'account': 'Momo',
        'category': 'Di chuyển',
        'amount': 120000.0,
        'type': 'expense',
        'daysAgo': 0,
        'note': 'Grab',
      },
      {
        'account': 'Tiền mặt',
        'category': 'Mua sắm',
        'amount': 450000.0,
        'type': 'expense',
        'daysAgo': 3,
        'note': 'Quần áo',
      },
      {
        'account': 'Vietcombank',
        'category': 'Hóa đơn',
        'amount': 350000.0,
        'type': 'expense',
        'daysAgo': 5,
        'note': 'Tiền điện',
      },
      {
        'account': 'Momo',
        'category': 'Thưởng',
        'amount': 800000.0,
        'type': 'income',
        'daysAgo': 10,
        'note': 'Thưởng dự án',
      },
    ];

    for (final t in sampleTransactions) {
      final date = now.subtract(Duration(days: t['daysAgo'] as int));
      budgetBatch.insert('transactions', {
        'account_id': accountIdByName[t['account']],
        'category_id': categoryIdByName[t['category']],
        'amount': t['amount'],
        'type': t['type'],
        'date': date.toIso8601String().split('T').first,
        'note': t['note'],
        'created_at': date.toIso8601String(),
      });
    }

    await budgetBatch.commit(noResult: true);
  }

  /// Calculate the current balance for an account based on its transactions
  Future<double> getAccountBalance(int accountId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT initial_balance + COALESCE((
        SELECT SUM(CASE WHEN type = 'income' THEN amount ELSE -amount END)
        FROM transactions
        WHERE account_id = ?
      ), 0) as balance
      FROM accounts
      WHERE id = ?
    ''', [accountId, accountId]);

    if (result.isNotEmpty && result.first['balance'] != null) {
      return (result.first['balance'] as num).toDouble();
    }
    return 0.0;
  }

  /// Calculate the total balance across all accounts
  Future<double> getTotalBalance() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT SUM(initial_balance) + COALESCE((
        SELECT SUM(CASE WHEN t.type = 'income' THEN t.amount ELSE -t.amount END)
        FROM transactions t
        JOIN accounts a ON t.account_id = a.id
      ), 0) as total_balance
      FROM accounts
    ''');

    if (result.isNotEmpty && result.first['total_balance'] != null) {
      return (result.first['total_balance'] as num).toDouble();
    }
    return 0.0;
  }
}
