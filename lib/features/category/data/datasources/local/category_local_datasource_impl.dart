import 'package:hupier/core/database/database_helper.dart';
import 'package:hupier/features/category/data/models/category_model.dart';

import 'category_local_datasource.dart';

class CategoryLocalDataSourceImpl implements CategoryLocalDataSource {
  final AppDatabase database;

  CategoryLocalDataSourceImpl(this.database);

  @override
  Future<List<CategoryModel>> getCategories() async {
    final db = await database.database;
    final maps = await db.query('categories');
    return maps.map((map) => CategoryModel.fromJson(map)).toList();
  }

  @override
  Future<List<CategoryModel>> getCategoriesByType(String type) async {
    final db = await database.database;
    final maps = await db.query(
      'categories',
      where: 'type = ?',
      whereArgs: [type],
    );
    return maps.map((map) => CategoryModel.fromJson(map)).toList();
  }

  @override
  Future<CategoryModel?> getCategoryById(int id) async {
    final db = await database.database;
    final maps = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return CategoryModel.fromJson(maps.first);
  }

  @override
  Future<int> createCategory(CategoryModel category) async {
    final db = await database.database;
    final id = await db.insert('categories', category.toJson());
    return id;
  }

  @override
  Future<void> updateCategory(CategoryModel category) async {
    final db = await database.database;
    await db.update(
      'categories',
      category.toJson(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  @override
  Future<void> deleteCategory(int id) async {
    final db = await database.database;
    await db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}