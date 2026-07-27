import 'package:hupier/features/category/domain/enums/category_type.dart';

class Category {
  final int? id;
  final String name;
  final CategoryType type;
  final String icon;
  final String color;

  Category({
    this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
  });
}