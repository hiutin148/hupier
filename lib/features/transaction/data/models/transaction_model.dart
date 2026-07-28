import 'package:flutter/material.dart';
import 'package:hupier/core/utils/extensions/datetime_extensions.dart';
import 'package:hupier/core/utils/extensions/string_extensions.dart';
import 'package:hupier/features/transaction/domain/entities/transaction.dart';
import 'package:hupier/features/transaction/domain/enums/transaction_type.dart';

class TransactionModel {
  final int? id;
  final int accountId;
  final int categoryId;
  final double amount;
  final DateTime date;
  final TimeOfDay? time;
  final String? note;
  final TransactionType type;

  const TransactionModel({
    this.id,
    required this.accountId,
    required this.categoryId,
    required this.amount,
    required this.date,
    this.note,
    required this.type,
    this.time,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as int?,
      accountId: json['account_id'] as int,
      categoryId: json['category_id'] as int,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      note: json['note'] as String?,
      type: TransactionType.fromDb(json['type'] as String),
      time: json['time'] != null
          ? (json['time'] as String).timeFromString
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'account_id': accountId,
    'category_id': categoryId,
    'amount': amount,
    'date': date.toIso8601String().split('T').first,
    'time': time?.formatTime,
    'note': note,
    'type': type.toDb(),
    'created_at': DateTime.now().toIso8601String(),
  };
}

extension TransactionModelExt on TransactionModel {
  Transaction get toEntity => Transaction(
    id: id,
    accountId: accountId,
    categoryId: categoryId,
    amount: amount,
    date: date,
    time: time,
    note: note,
    type: type,
  );
}
