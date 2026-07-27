class Budget {
  final int? id;
  final int categoryId;
  final DateTime month;
  final double limitAmount;

  Budget({
    this.id,
    required this.categoryId,
    required this.month,
    required this.limitAmount,
  });
}