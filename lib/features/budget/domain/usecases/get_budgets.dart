import 'package:dartz/dartz.dart';
import 'package:hupier/core/error/failures.dart';
import 'package:hupier/core/usecase/usecase.dart';
import 'package:hupier/features/budget/domain/entities/budget.dart';
import 'package:hupier/features/budget/domain/repositories/budget_repository.dart';

class GetBudgets implements UseCase<List<Budget>, void> {
  final BudgetRepository repository;

  GetBudgets(this.repository);

  @override
  Future<Either<Failure, List<Budget>>> call(void params) async {
    try {
      final result = await repository.getBudgets();
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}