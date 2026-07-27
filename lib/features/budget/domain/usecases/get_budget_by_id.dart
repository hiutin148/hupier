import 'package:dartz/dartz.dart';
import 'package:hupier/core/error/failures.dart';
import 'package:hupier/core/usecase/usecase.dart';
import 'package:hupier/features/budget/domain/entities/budget.dart';
import 'package:hupier/features/budget/domain/repositories/budget_repository.dart';

class GetBudgetById implements UseCase<Budget?, int> {
  final BudgetRepository repository;

  GetBudgetById(this.repository);

  @override
  Future<Either<Failure, Budget?>> call(int params) async {
    try {
      final result = await repository.getBudgetById(params);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}