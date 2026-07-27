import 'package:dartz/dartz.dart';
import 'package:hupier/core/error/failures.dart';
import 'package:hupier/core/usecase/usecase.dart';
import 'package:hupier/features/category/domain/entities/category.dart';
import 'package:hupier/features/category/domain/repositories/category_repository.dart';

class GetCategories implements UseCase<List<Category>, void> {
  final CategoryRepository repository;

  GetCategories(this.repository);

  @override
  Future<Either<Failure, List<Category>>> call(void params) async {
    try {
      final result = await repository.getCategories();
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}