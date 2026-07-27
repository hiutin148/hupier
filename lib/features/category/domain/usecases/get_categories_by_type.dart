import 'package:dartz/dartz.dart';
import 'package:hupier/core/error/failures.dart';
import 'package:hupier/core/usecase/usecase.dart';
import 'package:hupier/features/category/domain/entities/category.dart';
import 'package:hupier/features/category/domain/enums/category_type.dart';
import 'package:hupier/features/category/domain/repositories/category_repository.dart';

class GetCategoriesByType implements UseCase<List<Category>, CategoryType> {
  final CategoryRepository repository;

  GetCategoriesByType(this.repository);

  @override
  Future<Either<Failure, List<Category>>> call(CategoryType params) async {
    try {
      final result = await repository.getCategoriesByType(params);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}