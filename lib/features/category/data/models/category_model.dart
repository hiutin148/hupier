import 'package:hupier/features/category/domain/entities/category.dart';
import 'package:hupier/features/category/domain/enums/category_type.dart';

class CategoryModel {
  final int? id;
  final String name;
  final CategoryType type;
  final String icon;
  final String color;

  const CategoryModel({
    this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as int?,
      name: json['name'] as String,
      type: CategoryType.fromDb(json['type'] as String),
      icon: json['icon'] as String,
      color: json['color'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type.toDb(),
    'icon': icon,
    'color': color,
  };
}

extension CategoryModelExt on CategoryModel {
  Category get toEntity => Category(
    id: id,
    name: name,
    type: type,
    icon: icon,
    color: color,
  );
}