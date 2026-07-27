import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hupier/core/database/database_helper.dart';
import 'package:hupier/features/budget/data/datasources/local/budget_local_datasource_impl.dart';
import 'package:hupier/features/budget/data/repositories/budget_repository_impl.dart';
import 'package:hupier/features/budget/domain/entities/budget.dart';
import 'package:hupier/features/budget/domain/repositories/budget_repository.dart';
import 'package:hupier/features/budget/domain/usecases/create_budget.dart';
import 'package:hupier/features/budget/domain/usecases/delete_budget.dart';
import 'package:hupier/features/budget/domain/usecases/get_budget_by_id.dart';
import 'package:hupier/features/budget/domain/usecases/get_budgets.dart';
import 'package:hupier/features/budget/domain/usecases/update_budget.dart';

import 'budget_state.dart';

class BudgetNotifier extends AsyncNotifier<BudgetState> {
  @override
  FutureOr<BudgetState> build() async {
    final result = await ref.read(getBudgetsProvider).call(null);
    return result.fold(
      (failure) => throw Exception(failure.message),
      (budgets) => BudgetState(budgets: budgets),
    );
  }

  Future<void> createBudget(Budget budget) async {
    final result = await ref.read(createBudgetProvider).call(budget);
    result.fold(
      (failure) => throw Exception(failure.message),
      (id) async {
        // Refresh the state by refetching budgets
        final budgetsResult = await ref.read(getBudgetsProvider).call(null);
        budgetsResult.fold(
          (failure) => throw Exception(failure.message),
          (budgets) => state = AsyncData(BudgetState(budgets: budgets)),
        );
      },
    );
  }

  Future<void> updateBudget(Budget budget) async {
    final result = await ref.read(updateBudgetProvider).call(budget);
    result.fold(
      (failure) => throw Exception(failure.message),
      (_) async {
        // Refresh the state by refetching budgets
        final budgetsResult = await ref.read(getBudgetsProvider).call(null);
        budgetsResult.fold(
          (failure) => throw Exception(failure.message),
          (budgets) => state = AsyncData(BudgetState(budgets: budgets)),
        );
      },
    );
  }

  Future<void> deleteBudget(int id) async {
    final result = await ref.read(deleteBudgetProvider).call(id);
    result.fold(
      (failure) => throw Exception(failure.message),
      (_) async {
        // Refresh the state by refetching budgets
        final budgetsResult = await ref.read(getBudgetsProvider).call(null);
        budgetsResult.fold(
          (failure) => throw Exception(failure.message),
          (budgets) => state = AsyncData(BudgetState(budgets: budgets)),
        );
      },
    );
  }
}

final budgetNotifierProvider =
    AsyncNotifierProvider<BudgetNotifier, BudgetState>(
      () => BudgetNotifier(),
    );

// Use case providers
final getBudgetsProvider = Provider<GetBudgets>((ref) {
  return GetBudgets(ref.read(budgetRepositoryProvider));
});

final getBudgetByIdProvider = Provider<GetBudgetById>((ref) {
  return GetBudgetById(ref.read(budgetRepositoryProvider));
});

final createBudgetProvider = Provider<CreateBudget>((ref) {
  return CreateBudget(ref.read(budgetRepositoryProvider));
});

final updateBudgetProvider = Provider<UpdateBudget>((ref) {
  return UpdateBudget(ref.read(budgetRepositoryProvider));
});

final deleteBudgetProvider = Provider<DeleteBudget>((ref) {
  return DeleteBudget(ref.read(budgetRepositoryProvider));
});

// Repository provider
final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepositoryImpl(
    BudgetLocalDataSourceImpl(ref.read(appDatabaseProvider)),
  );
});