import 'package:hupier/features/budget/data/datasources/local/budget_local_datasource.dart';
import 'package:hupier/features/budget/data/models/budget_model.dart';
import 'package:hupier/features/budget/domain/entities/budget.dart';
import 'package:hupier/features/budget/domain/repositories/budget_repository.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  final BudgetLocalDataSource localDataSource;

  BudgetRepositoryImpl(this.localDataSource);

  @override
  Future<List<Budget>> getBudgets() async {
    final models = await localDataSource.getBudgets();
    return models.map((model) => model.toEntity).toList();
  }

  @override
  Future<List<Budget>> getBudgetsByMonth(int month, int year) async {
    final models = await localDataSource.getBudgetsByMonth(month, year);
    return models.map((model) => model.toEntity).toList();
  }

  @override
  Future<Budget?> getBudgetById(int id) async {
    final model = await localDataSource.getBudgetById(id);
    return model?.toEntity;
  }

  @override
  Future<Budget?> getBudgetByCategoryAndMonth(int categoryId, int month, int year) async {
    final model = await localDataSource.getBudgetByCategoryAndMonth(categoryId, month, year);
    return model?.toEntity;
  }

  @override
  Future<int> createBudget(Budget budget) async {
    final model = BudgetModel(
      categoryId: budget.categoryId,
      month: budget.month,
      limitAmount: budget.limitAmount,
    );
    return await localDataSource.createBudget(model);
  }

  @override
  Future<void> updateBudget(Budget budget) async {
    final model = BudgetModel(
      id: budget.id,
      categoryId: budget.categoryId,
      month: budget.month,
      limitAmount: budget.limitAmount,
    );
    await localDataSource.updateBudget(model);
  }

  @override
  Future<void> deleteBudget(int id) async {
    await localDataSource.deleteBudget(id);
  }

  @override
  Future<Map<String, dynamic>> getBudgetUsage(int budgetId) async {
    // This would require joining with transactions table
    // For now, return a simple implementation
    return {
      'spentAmount': 0.0,
      'remainingAmount': 0.0,
      'usagePercentage': 0.0,
      'status': 'normal',
    };
  }
}