import 'package:hupier/features/account/domain/entities/account.dart';
import 'package:hupier/features/account/domain/enums/account_type.dart';

class AccountModel {
  final int? id;
  final String? name;
  final AccountType? type;
  final double? initialBalance;
  final double? currentBalance;
  final String? createdAt;

  const AccountModel({
    required this.id,
    required this.name,
    required this.type,
    required this.initialBalance,
    required this.currentBalance,
    required this.createdAt,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      id: json['id'] as int?,
      name: json['name'] as String?,
      type: AccountType.fromDb(json['type'] as String),
      initialBalance: json['initial_balance'] as double?,
      currentBalance: json['current_balance'] as double?,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type?.toDb(),
    'initial_balance': initialBalance,
    'current_balance': currentBalance,
    'created_at': createdAt,
  };
}

extension AccountModelExt on AccountModel {
  Account get toEntity => Account(
    id: id,
    name: name,
    type: type,
    initialBalance: initialBalance,
    currentBalance: currentBalance,
    createdAt: createdAt,
  );
}
