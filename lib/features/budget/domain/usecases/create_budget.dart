import 'package:dartz/dartz.dart';
import 'package:hupier/core/error/failures.dart';
import 'package:hupier/core/usecase/usecase.dart';
import 'package:hupier/features/budget/domain/entities/budget.dart';
import 'package:hupier/features/budget/domain/repositories/budget_repository.dart';

class CreateBudget implements UseCase<int, Budget> {
  final BudgetRepository repository;

  CreateBudget(this.repository);

  @override
  Future<Either<Failure, int>> call(Budget params) async {
    try {
      final result = await repository.createBudget(params);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}