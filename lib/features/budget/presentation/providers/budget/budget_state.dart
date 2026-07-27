import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hupier/features/budget/domain/entities/budget.dart';

part 'budget_state.freezed.dart';

@freezed
abstract class BudgetState with _$BudgetState {
  const factory BudgetState({
    required List<Budget> budgets,
  }) = _BudgetState;
}