import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hupier/core/database/database_helper.dart';
import 'package:hupier/features/category/data/datasources/local/category_local_datasource_impl.dart';
import 'package:hupier/features/category/data/repositories/category_repository_impl.dart';
import 'package:hupier/features/category/domain/entities/category.dart';
import 'package:hupier/features/category/domain/repositories/category_repository.dart';
import 'package:hupier/features/category/domain/usecases/create_category.dart';
import 'package:hupier/features/category/domain/usecases/delete_category.dart';
import 'package:hupier/features/category/domain/usecases/get_categories.dart';
import 'package:hupier/features/category/domain/usecases/update_category.dart';

import 'category_state.dart';

class CategoryNotifier extends AsyncNotifier<CategoryState> {
  @override
  FutureOr<CategoryState> build() async {
    final result = await ref.read(getCategoriesProvider).call(null);
    return result.fold(
      (failure) => throw Exception(failure.message),
      (categories) => CategoryState(categories: categories),
    );
  }

  Future<void> createCategory(Category category) async {
    final result = await ref.read(createCategoryProvider).call(category);
    result.fold(
      (failure) => throw Exception(failure.message),
      (id) async {
        // Refresh the state by refetching categories
        final categoriesResult = await ref.read(getCategoriesProvider).call(null);
        categoriesResult.fold(
          (failure) => throw Exception(failure.message),
          (categories) => state = AsyncData(CategoryState(categories: categories)),
        );
      },
    );
  }

  Future<void> updateCategory(Category category) async {
    final result = await ref.read(updateCategoryProvider).call(category);
    result.fold(
      (failure) => throw Exception(failure.message),
      (_) async {
        // Refresh the state by refetching categories
        final categoriesResult = await ref.read(getCategoriesProvider).call(null);
        categoriesResult.fold(
          (failure) => throw Exception(failure.message),
          (categories) => state = AsyncData(CategoryState(categories: categories)),
        );
      },
    );
  }

  Future<void> deleteCategory(int id) async {
    final result = await ref.read(deleteCategoryProvider).call(id);
    result.fold(
      (failure) => throw Exception(failure.message),
      (_) async {
        // Refresh the state by refetching categories
        final categoriesResult = await ref.read(getCategoriesProvider).call(null);
        categoriesResult.fold(
          (failure) => throw Exception(failure.message),
          (categories) => state = AsyncData(CategoryState(categories: categories)),
        );
      },
    );
  }
}

final categoryNotifierProvider =
    AsyncNotifierProvider<CategoryNotifier, CategoryState>(
      () => CategoryNotifier(),
    );

// Use case providers
final getCategoriesProvider = Provider<GetCategories>((ref) {
  return GetCategories(ref.read(categoryRepositoryProvider));
});

final createCategoryProvider = Provider<CreateCategory>((ref) {
  return CreateCategory(ref.read(categoryRepositoryProvider));
});

final updateCategoryProvider = Provider<UpdateCategory>((ref) {
  return UpdateCategory(ref.read(categoryRepositoryProvider));
});

final deleteCategoryProvider = Provider<DeleteCategory>((ref) {
  return DeleteCategory(ref.read(categoryRepositoryProvider));
});

// Repository provider
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepositoryImpl(
    CategoryLocalDataSourceImpl(ref.read(appDatabaseProvider)),
  );
});