import 'package:hupier/features/budget/domain/entities/budget.dart';

abstract class BudgetRepository {
  Future<List<Budget>> getBudgets();
  Future<List<Budget>> getBudgetsByMonth(int month, int year);
  Future<Budget?> getBudgetById(int id);
  Future<Budget?> getBudgetByCategoryAndMonth(int categoryId, int month, int year);
  Future<int> createBudget(Budget budget);
  Future<void> updateBudget(Budget budget);
  Future<void> deleteBudget(int id);
  Future<Map<String, dynamic>> getBudgetUsage(int budgetId);
}