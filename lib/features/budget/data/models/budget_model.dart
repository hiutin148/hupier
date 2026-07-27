import 'package:hupier/features/budget/domain/entities/budget.dart';

class BudgetModel {
  final int? id;
  final int categoryId;
  final DateTime month;
  final double limitAmount;

  const BudgetModel({
    this.id,
    required this.categoryId,
    required this.month,
    required this.limitAmount,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: json['id'] as int?,
      categoryId: json['category_id'] as int,
      month: DateTime.parse('${json['month']}-01'), // Parse as first day of month
      limitAmount: (json['limit_amount'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'category_id': categoryId,
    'month': '${month.year}-${month.month.toString().padLeft(2, '0')}',
    'limit_amount': limitAmount,
  };
}

extension BudgetModelExt on BudgetModel {
  Budget get toEntity => Budget(
    id: id,
    categoryId: categoryId,
    month: month,
    limitAmount: limitAmount,
  );
}