import 'package:hupier/features/budget/data/models/budget_model.dart';

abstract class BudgetLocalDataSource {
  Future<List<BudgetModel>> getBudgets();
  Future<List<BudgetModel>> getBudgetsByMonth(int month, int year);
  Future<BudgetModel?> getBudgetById(int id);
  Future<BudgetModel?> getBudgetByCategoryAndMonth(int categoryId, int month, int year);
  Future<int> createBudget(BudgetModel budget);
  Future<void> updateBudget(BudgetModel budget);
  Future<void> deleteBudget(int id);
}