import 'package:dartz/dartz.dart';
import 'package:hupier/core/error/failures.dart';
import 'package:hupier/core/usecase/usecase.dart';
import 'package:hupier/features/transaction/domain/repositories/transaction_repository.dart';

class GetExpenseSummaryByCategory implements UseCase<Map<int, double>, (int month, int year)> {
  final TransactionRepository repository;

  GetExpenseSummaryByCategory(this.repository);

  @override
  Future<Either<Failure, Map<int, double>>> call((int month, int year) params) async {
    try {
      final result = await repository.getExpenseSummaryByCategory(params.$1, params.$2);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}