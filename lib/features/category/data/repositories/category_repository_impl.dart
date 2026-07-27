import 'package:hupier/features/category/data/datasources/local/category_local_datasource.dart';
import 'package:hupier/features/category/data/models/category_model.dart';
import 'package:hupier/features/category/domain/entities/category.dart';
import 'package:hupier/features/category/domain/enums/category_type.dart';
import 'package:hupier/features/category/domain/repositories/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryLocalDataSource localDataSource;

  CategoryRepositoryImpl(this.localDataSource);

  @override
  Future<List<Category>> getCategories() async {
    final models = await localDataSource.getCategories();
    return models.map((model) => model.toEntity).toList();
  }

  @override
  Future<List<Category>> getCategoriesByType(CategoryType type) async {
    final models = await localDataSource.getCategoriesByType(type.toDb());
    return models.map((model) => model.toEntity).toList();
  }

  @override
  Future<Category?> getCategoryById(int id) async {
    final model = await localDataSource.getCategoryById(id);
    return model?.toEntity;
  }

  @override
  Future<int> createCategory(Category category) async {
    final model = CategoryModel(
      name: category.name,
      type: category.type,
      icon: category.icon,
      color: category.color,
    );
    return await localDataSource.createCategory(model);
  }

  @override
  Future<void> updateCategory(Category category) async {
    final model = CategoryModel(
      id: category.id,
      name: category.name,
      type: category.type,
      icon: category.icon,
      color: category.color,
    );
    await localDataSource.updateCategory(model);
  }

  @override
  Future<void> deleteCategory(int id) async {
    await localDataSource.deleteCategory(id);
  }
}