import 'package:hupier/features/account/domain/enums/account_type.dart';

class Account {
  final int? id;
  final String? name;
  final AccountType? type;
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
