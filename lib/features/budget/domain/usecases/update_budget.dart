import 'package:dartz/dartz.dart';
import 'package:hupier/core/error/failures.dart';
import 'package:hupier/core/usecase/usecase.dart';
import 'package:hupier/features/budget/domain/entities/budget.dart';
import 'package:hupier/features/budget/domain/repositories/budget_repository.dart';

class UpdateBudget implements UseCase<void, Budget> {
  final BudgetRepository repository;

  UpdateBudget(this.repository);

  @override
  Future<Either<Failure, void>> call(Budget params) async {
    try {
      await repository.updateBudget(params);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}