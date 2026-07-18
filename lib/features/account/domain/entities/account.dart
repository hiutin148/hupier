class Account {
  final int? id;
  final String? name;
  final String? type;
  final double? initialBalance;
  final double? currentBalance;
  final String? createdAt;

  Account({
    required this.id,
    required this.name,
    required this.type,
    required this.initialBalance,
    required this.currentBalance,
    required this.createdAt,
  });
}
