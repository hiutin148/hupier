import 'package:dartz/dartz.dart';
import 'package:hupier/core/error/failures.dart';
import 'package:hupier/core/usecase/usecase.dart';
import 'package:hupier/features/transaction/domain/entities/transaction.dart';
import 'package:hupier/features/transaction/domain/repositories/transaction_repository.dart';

class GetTransactions implements UseCase<List<Transaction>, void> {
  final TransactionRepository repository;

  GetTransactions(this.repository);

  @override
  Future<Either<Failure, List<Transaction>>> call(void params) async {
    try {
      final result = await repository.getTransactions();
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}