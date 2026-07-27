import 'package:hupier/core/database/database_helper.dart';
import 'package:hupier/features/budget/data/models/budget_model.dart';

import 'budget_local_datasource.dart';

class BudgetLocalDataSourceImpl implements BudgetLocalDataSource {
  final AppDatabase database;

  BudgetLocalDataSourceImpl(this.database);

  @override
  Future<List<BudgetModel>> getBudgets() async {
    final db = await database.database;
    final maps = await db.query('budgets');
    return maps.map((map) => BudgetModel.fromJson(map)).toList();
  }

  @override
  Future<List<BudgetModel>> getBudgetsByMonth(int month, int year) async {
    final db = await database.database;
    final maps = await db.query(
      'budgets',
      where: 'month = ?',
      whereArgs: ['$year-${month.toString().padLeft(2, '0')}'],
    );
    return maps.map((map) => BudgetModel.fromJson(map)).toList();
  }

  @override
  Future<BudgetModel?> getBudgetById(int id) async {
    final db = await database.database;
    final maps = await db.query(
      'budgets',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return BudgetModel.fromJson(maps.first);
  }

  @override
  Future<BudgetModel?> getBudgetByCategoryAndMonth(int categoryId, int month, int year) async {
    final db = await database.database;
    final maps = await db.query(
      'budgets',
      where: 'category_id = ? AND month = ?',
      whereArgs: [categoryId, '$year-${month.toString().padLeft(2, '0')}'],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return BudgetModel.fromJson(maps.first);
  }

  @override
  Future<int> createBudget(BudgetModel budget) async {
    final db = await database.database;
    final id = await db.insert('budgets', budget.toJson());
    return id;
  }

  @override
  Future<void> updateBudget(BudgetModel budget) async {
    final db = await database.database;
    await db.update(
      'budgets',
      budget.toJson(),
      where: 'id = ?',
      whereArgs: [budget.id],
    );
  }

  @override
  Future<void> deleteBudget(int id) async {
    final db = await database.database;
    await db.delete(
      'budgets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}