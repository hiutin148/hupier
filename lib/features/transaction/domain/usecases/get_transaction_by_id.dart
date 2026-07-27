import 'package:dartz/dartz.dart';
import 'package:hupier/core/error/failures.dart';
import 'package:hupier/core/usecase/usecase.dart';
import 'package:hupier/features/transaction/domain/entities/transaction.dart';
import 'package:hupier/features/transaction/domain/repositories/transaction_repository.dart';

class GetTransactionById implements UseCase<Transaction?, int> {
  final TransactionRepository repository;

  GetTransactionById(this.repository);

  @override
  Future<Either<Failure, Transaction?>> call(int params) async {
    try {
      final result = await repository.getTransactionById(params);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}