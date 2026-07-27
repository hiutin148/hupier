import 'package:dartz/dartz.dart';
import 'package:hupier/core/error/failures.dart';
import 'package:hupier/core/usecase/usecase.dart';
import 'package:hupier/features/category/domain/entities/category.dart';
import 'package:hupier/features/category/domain/repositories/category_repository.dart';

class GetCategoryById implements UseCase<Category?, int> {
  final CategoryRepository repository;

  GetCategoryById(this.repository);

  @override
  Future<Either<Failure, Category?>> call(int params) async {
    try {
      final result = await repository.getCategoryById(params);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}