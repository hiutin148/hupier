import 'package:hupier/core/database/database_helper.dart';
import 'package:hupier/features/transaction/data/models/transaction_model.dart';

import 'transaction_local_datasource.dart';

class TransactionLocalDataSourceImpl implements TransactionLocalDataSource {
  final AppDatabase database;

  TransactionLocalDataSourceImpl(this.database);

  @override
  Future<List<TransactionModel>> getTransactions() async {
    final db = await database.database;
    final maps = await db.query('transactions', orderBy: 'date DESC');
    return maps.map((map) => TransactionModel.fromJson(map)).toList();
  }

  @override
  Future<List<TransactionModel>> getTransactionsByAccount(int accountId) async {
    final db = await database.database;
    final maps = await db.query(
      'transactions',
      where: 'account_id = ?',
      whereArgs: [accountId],
      orderBy: 'date DESC',
    );
    return maps.map((map) => TransactionModel.fromJson(map)).toList();
  }

  @override
  Future<List<TransactionModel>> getTransactionsByCategory(int categoryId) async {
    final db = await database.database;
    final maps = await db.query(
      'transactions',
      where: 'category_id = ?',
      whereArgs: [categoryId],
      orderBy: 'date DESC',
    );
    return maps.map((map) => TransactionModel.fromJson(map)).toList();
  }

  @override
  Future<List<TransactionModel>> getTransactionsByDateRange(DateTime startDate, DateTime endDate) async {
    final db = await database.database;
    final maps = await db.query(
      'transactions',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [startDate.toIso8601String().split('T').first, endDate.toIso8601String().split('T').first],
      orderBy: 'date DESC',
    );
    return maps.map((map) => TransactionModel.fromJson(map)).toList();
  }

  @override
  Future<TransactionModel?> getTransactionById(int id) async {
    final db = await database.database;
    final maps = await db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return TransactionModel.fromJson(maps.first);
  }

  @override
  Future<int> createTransaction(TransactionModel transaction) async {
    final db = await database.database;
    final id = await db.insert('transactions', transaction.toJson());
    return id;
  }

  @override
  Future<void> updateTransaction(TransactionModel transaction) async {
    final db = await database.database;
    await db.update(
      'transactions',
      transaction.toJson(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  @override
  Future<void> deleteTransaction(int id) async {
    final db = await database.database;
    await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<double> getMonthlyIncome(int month, int year) async {
    final db = await database.database;
    final result = await db.rawQuery('''
      SELECT COALESCE(SUM(amount), 0) as total
      FROM transactions
      WHERE type = 'income'
      AND strftime('%m', date) = ?
      AND strftime('%Y', date) = ?
    ''', [month.toString().padLeft(2, '0'), year.toString()]);

    if (result.isNotEmpty && result.first['total'] != null) {
      return (result.first['total'] as num).toDouble();
    }
    return 0.0;
  }

  @override
  Future<double> getMonthlyExpense(int month, int year) async {
    final db = await database.database;
    final result = await db.rawQuery('''
      SELECT COALESCE(SUM(amount), 0) as total
      FROM transactions
      WHERE type = 'expense'
      AND strftime('%m', date) = ?
      AND strftime('%Y', date) = ?
    ''', [month.toString().padLeft(2, '0'), year.toString()]);

    if (result.isNotEmpty && result.first['total'] != null) {
      return (result.first['total'] as num).toDouble();
    }
    return 0.0;
  }

  @override
  Future<Map<int, double>> getExpenseSummaryByCategory(int month, int year) async {
    final db = await database.database;
    final maps = await db.rawQuery('''
      SELECT category_id, COALESCE(SUM(amount), 0) as total
      FROM transactions
      WHERE type = 'expense'
      AND strftime('%m', date) = ?
      AND strftime('%Y', date) = ?
      GROUP BY category_id
    ''', [month.toString().padLeft(2, '0'), year.toString()]);

    final result = <int, double>{};
    for (final map in maps) {
      final categoryId = map['category_id'] as int;
      final total = (map['total'] as num).toDouble();
      result[categoryId] = total;
    }
    return result;
  }
}